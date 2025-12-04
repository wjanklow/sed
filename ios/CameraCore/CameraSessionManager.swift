import Foundation
import Combine

struct ExposureSettings: Equatable {
    var iso: Float
    var shutterSpeed: Double // seconds
    var exposureCompensation: Float
}

@MainActor
final class CameraSessionManager: ObservableObject, CameraSessionControlling {
    @Published private(set) var exposureSettings: ExposureSettings
    @Published var isAutoExposureEnabled: Bool = true
    @Published private(set) var currentPack: CameraPack

    private let isoRange: ClosedRange<Float> = 100...3200
    private let shutterRange: ClosedRange<Double> = (1.0 / 30.0)...1.0
    private let exposureCompRange: ClosedRange<Float> = -2...2

    init(pack: CameraPack) {
        let defaults = ExposureSettings(
            iso: Float(pack.lensProfile.defaultISO),
            shutterSpeed: pack.lensProfile.defaultShutterSpeed,
            exposureCompensation: 0
        )
        self.currentPack = pack
        self.exposureSettings = defaults
    }

    func configure(with pack: CameraPack) {
        currentPack = pack
        exposureSettings = ExposureSettings(
            iso: Float(pack.lensProfile.defaultISO),
            shutterSpeed: pack.lensProfile.defaultShutterSpeed,
            exposureCompensation: 0
        )
        isAutoExposureEnabled = true
    }

    func captureStill(for pack: CameraPack) async throws {
        // Placeholder stub until AVFoundation pipeline is wired.
        try await Task.sleep(nanoseconds: 400_000_000)
    }

    func setISO(_ iso: Float) {
        isAutoExposureEnabled = false
        exposureSettings.iso = clampISO(iso)
    }

    func setShutterSpeed(_ shutterSpeed: Double) {
        isAutoExposureEnabled = false
        exposureSettings.shutterSpeed = clampShutter(shutterSpeed)
    }

    func setExposureCompensation(_ compensation: Float) {
        exposureSettings.exposureCompensation = clampExposureComp(compensation)
    }

    func setAutoExposureEnabled(_ isEnabled: Bool) {
        isAutoExposureEnabled = isEnabled
        if isEnabled {
            applyAutoExposure(meteringValue: 0.5)
        }
    }

    /// Simulate metering-based adjustments. `meteringValue` is 0 (dark) to 1 (bright).
    func applyAutoExposure(meteringValue: Double) {
        guard isAutoExposureEnabled else { return }
        let normalized = max(0, min(1, meteringValue))
        let iso = isoRange.upperBound - Float(normalized) * (isoRange.upperBound - isoRange.lowerBound)
        let shutter = shutterRange.lowerBound + (1 - normalized) * (shutterRange.upperBound - shutterRange.lowerBound)
        exposureSettings.iso = clampISO(iso)
        exposureSettings.shutterSpeed = clampShutter(shutter)
    }

    private func clampISO(_ iso: Float) -> Float {
        min(max(iso, isoRange.lowerBound), isoRange.upperBound)
    }

    private func clampShutter(_ shutter: Double) -> Double {
        min(max(shutter, shutterRange.lowerBound), shutterRange.upperBound)
    }

    private func clampExposureComp(_ value: Float) -> Float {
        min(max(value, exposureCompRange.lowerBound), exposureCompRange.upperBound)
    }
}

