import Foundation

public struct FlashSettings: Equatable {
    public var isEnabled: Bool
    public var selectedGel: FlashGel?
    public var intensity: Double
}

@MainActor
final class FlashController: ObservableObject {
    @Published private(set) var settings: FlashSettings
    private(set) var capabilities: FlashCapabilities?

    init(capabilities: FlashCapabilities?) {
        self.capabilities = capabilities
        if let capabilities, capabilities.supportsFlash {
            let gel = capabilities.availableGels.first
            settings = FlashSettings(
                isEnabled: true,
                selectedGel: gel,
                intensity: capabilities.defaultIntensity
            )
        } else {
            settings = FlashSettings(isEnabled: false, selectedGel: nil, intensity: 0)
        }
    }

    var isAvailable: Bool {
        capabilities?.supportsFlash == true
    }

    var availableGels: [FlashGel] {
        capabilities?.availableGels ?? []
    }

    var intensityRange: ClosedRange<Double> {
        guard let capabilities else { return 0...1 }
        return capabilities.minIntensity...capabilities.maxIntensity
    }

    func updateCapabilities(_ capabilities: FlashCapabilities?) {
        self.capabilities = capabilities
        guard let capabilities, capabilities.supportsFlash else {
            settings = FlashSettings(isEnabled: false, selectedGel: nil, intensity: 0)
            return
        }
        let gel = capabilities.availableGels.contains(where: { $0 == settings.selectedGel }) ? settings.selectedGel : capabilities.availableGels.first
        settings = FlashSettings(
            isEnabled: settings.isEnabled,
            selectedGel: gel,
            intensity: clampIntensity(settings.intensity)
        )
    }

    func toggleEnabled() {
        guard isAvailable else { return }
        settings.isEnabled.toggle()
    }

    func setGel(_ gel: FlashGel?) {
        guard let gel, availableGels.contains(gel) else {
            settings.selectedGel = nil
            return
        }
        settings.selectedGel = gel
    }

    func setIntensity(_ intensity: Double) {
        settings.intensity = clampIntensity(intensity)
    }

    private func clampIntensity(_ value: Double) -> Double {
        let range = intensityRange
        return min(max(value, range.lowerBound), range.upperBound)
    }
}

