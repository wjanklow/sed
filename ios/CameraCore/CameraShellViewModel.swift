import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

protocol CameraSessionControlling {
    func captureStill(for pack: CameraPack) async throws
}

enum HapticEvent {
    case shutter
    case filmAdvance
    case countdownTick
}

protocol HapticEngineProviding {
    func play(_ event: HapticEvent)
}

final class SystemHapticsEngine: HapticEngineProviding {
    func play(_ event: HapticEvent) {
#if canImport(UIKit)
        switch event {
        case .shutter:
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.prepare()
            generator.impactOccurred()
        case .filmAdvance:
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.prepare()
            generator.impactOccurred()
        case .countdownTick:
            let generator = UISelectionFeedbackGenerator()
            generator.prepare()
            generator.selectionChanged()
        }
#endif
    }
}

enum StabilizationStatus: String {
    case stable
    case caution
    case warning

    var message: String {
        switch self {
        case .stable: return "Stable"
        case .caution: return "Hold steady"
        case .warning: return "Too much motion"
        }
    }
}

enum CaptureTimerMode: Identifiable, Hashable {
    case off
    case three
    case ten
    case custom(Int)

    var id: String {
        switch self {
        case .off: return "off"
        case .three: return "3"
        case .ten: return "10"
        case .custom(let value): return "custom-\(value)"
        }
    }

    var label: String {
        switch self {
        case .off: return "Off"
        case .three: return "3s"
        case .ten: return "10s"
        case .custom(let value): return "\(value)s"
        }
    }

    var durationSeconds: Int {
        switch self {
        case .off: return 0
        case .three: return 3
        case .ten: return 10
        case .custom(let value): return value
        }
    }
}

@MainActor
final class CameraShellViewModel: ObservableObject {
    @Published var isLeftHanded: Bool
    @Published private(set) var isAdvancingFilm: Bool = false
    @Published private(set) var isShutterEnabled: Bool = true
    @Published var statusText: String = "Ready"
    @Published var timerMode: CaptureTimerMode = .off
    @Published private(set) var countdownRemaining: Int?
    @Published private(set) var stabilizationStatus: StabilizationStatus = .stable
    @Published private(set) var customTimerSeconds: Int = 5
    @Published private(set) var doubleExposureEnabled: Bool
    @Published private(set) var awaitingSecondExposure: Bool = false
    @Published private(set) var blendMode: DoubleExposureBlendMode = .additive

    let pack: CameraPack
    private let session: CameraSessionControlling
    private let haptics: HapticEngineProviding
    private var countdownTask: Task<Void, Never>?
    let flashController: FlashController
    let accessoryEngine: AccessoryEngine
    let doubleExposureController: DoubleExposureController
    let analytics: AnalyticsService?
    @Published var selectedVideoProfile: VideoProfile?

    init(
        pack: CameraPack,
        session: CameraSessionControlling,
        haptics: HapticEngineProviding = SystemHapticsEngine(),
        isLeftHanded: Bool = false,
        analytics: AnalyticsService? = nil
    ) {
        self.pack = pack
        self.session = session
        self.haptics = haptics
        self.isLeftHanded = isLeftHanded
        self.flashController = FlashController(capabilities: pack.flashCapabilities)
        self.accessoryEngine = AccessoryEngine(specs: pack.accessorySpecs)
        self.doubleExposureController = DoubleExposureController(isEnabled: false)
        self.doubleExposureEnabled = false
        self.awaitingSecondExposure = false
        self.blendMode = .additive
        self.selectedVideoProfile = pack.videoProfiles.first
        self.analytics = analytics
    }

    deinit {
        countdownTask?.cancel()
    }

    func triggerShutter() {
        guard isShutterEnabled else { return }
        if timerMode.durationSeconds > 0 {
            startCountdown()
        } else {
            Task { [weak self] in
                await self?.executeCapture()
            }
        }
    }

    func advanceFilmLever() {
        guard !isAdvancingFilm else { return }
        isAdvancingFilm = true
        statusText = "Advancing film…"
        haptics.play(.filmAdvance)
        Task {
            try? await Task.sleep(nanoseconds: 900_000_000)
            isAdvancingFilm = false
            statusText = "Ready"
        }
    }

    func setLeftHanded(_ isLeftHanded: Bool) {
        guard self.isLeftHanded != isLeftHanded else { return }
        self.isLeftHanded = isLeftHanded
        statusText = isLeftHanded ? "Left-handed mode" : "Right-handed mode"
    }

    func setTimerMode(_ mode: CaptureTimerMode) {
        timerMode = mode
        if case .custom(let value) = mode {
            customTimerSeconds = value
        }
        countdownTask?.cancel()
        countdownTask = nil
        countdownRemaining = nil
        isShutterEnabled = true
        statusText = mode == .off ? "Timer off" : "Timer set to \(mode.durationSeconds)s"
    }

    func setCustomTimer(seconds: Int) {
        let sanitized = min(max(seconds, 1), 30)
        customTimerSeconds = sanitized
        setTimerMode(.custom(sanitized))
    }

    func updateMotionMagnitude(_ magnitude: Double) {
        let clamped = max(0, min(1, magnitude))
        let newStatus: StabilizationStatus
        switch clamped {
        case 0..<0.35:
            newStatus = .stable
        case 0.35..<0.65:
            newStatus = .caution
        default:
            newStatus = .warning
        }
        if newStatus != stabilizationStatus {
            stabilizationStatus = newStatus
            if newStatus != .stable {
                statusText = newStatus.message
            } else if countdownRemaining == nil {
                statusText = "Ready"
            }
        }
    }

    private func startCountdown() {
        guard countdownTask == nil else { return }
        let duration = timerMode.durationSeconds
        isShutterEnabled = false
        countdownTask = Task { [weak self] in
            guard let self else { return }
            for remaining in stride(from: duration, to: 0, by: -1) {
                countdownRemaining = remaining
                statusText = "Capturing in \(remaining)s"
                haptics.play(.countdownTick)
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard !Task.isCancelled else { return }
            }
            countdownRemaining = nil
            countdownTask = nil
            await executeCapture()
        }
    }

    private func executeCapture() async {
        statusText = "Capturing…"
        haptics.play(.shutter)
        do {
            try await session.captureStill(for: pack)
            let action = doubleExposureController.registerCapture()
            switch action {
            case .singleExposure:
                statusText = "Stored in \(pack.displayName) roll"
                analytics?.log(.captureCompleted(cameraID: pack.id))
            case .storedFirstExposure:
                awaitingSecondExposure = true
                statusText = "First exposure saved"
                isShutterEnabled = true
                analytics?.log(.doubleExposureUsed(cameraID: pack.id))
                return
            case .completedComposite:
                awaitingSecondExposure = false
                statusText = "Double exposure created"
            }
        } catch {
            statusText = "Capture failed"
            awaitingSecondExposure = false
            doubleExposureController.cancelPendingExposure()
        }
        try? await Task.sleep(nanoseconds: 500_000_000)
        isShutterEnabled = true
        if stabilizationStatus == .stable {
            statusText = "Ready"
        } else {
            statusText = stabilizationStatus.message
        }
    }

    func toggleFlashEnabled() {
        flashController.toggleEnabled()
        statusText = flashController.settings.isEnabled ? "Flash on" : "Flash off"
    }

    func selectFlashGel(_ gel: FlashGel) {
        flashController.setGel(gel)
        statusText = "Flash gel \(gel.displayName)"
    }

    func setFlashIntensity(_ intensity: Double) {
        flashController.setIntensity(intensity)
    }

    func toggleDoubleExposure() {
        guard pack.supportsDoubleExposure else { return }
        doubleExposureController.toggle()
        doubleExposureEnabled = doubleExposureController.isEnabled
        awaitingSecondExposure = doubleExposureController.awaitingSecondExposure
        statusText = doubleExposureEnabled ? "Double exposure enabled" : "Double exposure off"
        if !doubleExposureEnabled {
            blendMode = doubleExposureController.blendMode
        }
    }

    func setBlendMode(_ mode: DoubleExposureBlendMode) {
        doubleExposureController.setBlendMode(mode)
        blendMode = mode
        statusText = "Blend: \(mode.label)"
    }

    func toggleAccessory(_ spec: AccessorySpec) {
        accessoryEngine.toggle(spec)
        if accessoryEngine.state(for: spec)?.isEnabled == true {
            statusText = "\(spec.type.displayName) enabled"
        } else {
            statusText = "\(spec.type.displayName) off"
        }
    }

    func setAccessoryParameter(_ spec: AccessorySpec, value: Double) {
        accessoryEngine.setParameter(for: spec, value: value)
        statusText = "\(spec.type.displayName) \(Int(value * 100))%"
    }

    func setVideoProfile(_ profile: VideoProfile) {
        guard pack.videoProfiles.contains(profile) else { return }
        selectedVideoProfile = profile
        statusText = "\(profile.displayName) profile selected"
    }
}

#if DEBUG
final class MockCameraSessionController: CameraSessionControlling {
    func captureStill(for pack: CameraPack) async throws {
        try await Task.sleep(nanoseconds: 600_000_000)
    }
}
#endif

