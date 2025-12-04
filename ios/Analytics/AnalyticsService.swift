import Foundation

@MainActor
final class AnalyticsService: ObservableObject {
    @Published private(set) var isOptedIn: Bool
    private let preferences: SettingsPreferencesStore

    init(preferences: SettingsPreferencesStore) {
        self.preferences = preferences
        self.isOptedIn = preferences.analyticsOptIn
        preferences.$analyticsOptIn.assign(to: &$isOptedIn)
    }

    func log(_ event: AnalyticsEvent) {
        guard isOptedIn else { return }
        // Placeholder logging implementation
        print("[Analytics] \(event.name) \(event.metadata)")
    }
}

