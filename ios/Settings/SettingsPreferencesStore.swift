import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english
    case spanish
    case japanese

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: return "System Default"
        case .english: return "English"
        case .spanish: return "Español"
        case .japanese: return "日本語"
        }
    }
}

@MainActor
final class SettingsPreferencesStore: ObservableObject {
    @Published private(set) var analyticsOptIn: Bool
    @Published private(set) var selectedLanguage: AppLanguage

    private let defaults: UserDefaults
    private let analyticsKey = "settings.analyticsOptIn"
    private let languageKey = "settings.language"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.analyticsOptIn = defaults.object(forKey: analyticsKey) as? Bool ?? false
        if let raw = defaults.string(forKey: languageKey), let language = AppLanguage(rawValue: raw) {
            self.selectedLanguage = language
        } else {
            self.selectedLanguage = .system
        }
    }

    func setAnalyticsOptIn(_ value: Bool) {
        analyticsOptIn = value
        defaults.set(value, forKey: analyticsKey)
    }

    func selectLanguage(_ language: AppLanguage) {
        selectedLanguage = language
        defaults.set(language.rawValue, forKey: languageKey)
    }
}

