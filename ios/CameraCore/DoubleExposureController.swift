import Foundation
import Combine

enum DoubleExposureBlendMode: String, CaseIterable, Identifiable {
    case additive
    case lighten

    var id: String { rawValue }

    var label: String {
        switch self {
        case .additive: return "Add"
        case .lighten: return "Lighten"
        }
    }
}

enum DoubleExposureCaptureAction {
    case singleExposure
    case storedFirstExposure
    case completedComposite
}

@MainActor
final class DoubleExposureController: ObservableObject {
    @Published private(set) var isEnabled: Bool
    @Published private(set) var awaitingSecondExposure: Bool = false
    @Published var blendMode: DoubleExposureBlendMode = .additive
    @Published private(set) var firstExposureTimestamp: Date?

    init(isEnabled: Bool = false) {
        self.isEnabled = isEnabled
    }

    func setEnabled(_ isEnabled: Bool) {
        guard self.isEnabled != isEnabled else { return }
        self.isEnabled = isEnabled
        if !isEnabled {
            awaitingSecondExposure = false
            firstExposureTimestamp = nil
        }
    }

    func toggle() {
        setEnabled(!isEnabled)
    }

    func setBlendMode(_ mode: DoubleExposureBlendMode) {
        blendMode = mode
    }

    func cancelPendingExposure() {
        awaitingSecondExposure = false
        firstExposureTimestamp = nil
    }

    func registerCapture() -> DoubleExposureCaptureAction {
        guard isEnabled else {
            awaitingSecondExposure = false
            firstExposureTimestamp = nil
            return .singleExposure
        }

        if !awaitingSecondExposure {
            awaitingSecondExposure = true
            firstExposureTimestamp = Date()
            return .storedFirstExposure
        } else {
            awaitingSecondExposure = false
            firstExposureTimestamp = nil
            return .completedComposite
        }
    }
}

