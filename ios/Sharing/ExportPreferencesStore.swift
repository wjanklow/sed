import Foundation
import Combine

@MainActor
final class ExportPreferencesStore: ObservableObject {
    @Published private(set) var includeWatermark: Bool

    private let defaults: UserDefaults
    private let key = "export.includeWatermark"
    private let isProSubscriber: () -> Bool

    init(defaults: UserDefaults = .standard, isProSubscriber: @escaping () -> Bool) {
        self.defaults = defaults
        self.isProSubscriber = isProSubscriber
        self.includeWatermark = defaults.object(forKey: key) as? Bool ?? true
    }

    func setIncludeWatermark(_ value: Bool) {
        guard isProSubscriber() else {
            includeWatermark = true
            return
        }
        includeWatermark = value
        defaults.set(value, forKey: key)
    }
}

