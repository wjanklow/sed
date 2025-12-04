import SwiftUI
import AuthenticationServices

struct SettingsView: View {
    @ObservedObject var preferences: SettingsPreferencesStore
    @ObservedObject var subscriptionManager: SubscriptionManager
    @ObservedObject var analytics: AnalyticsService

    var onContactSupport: () -> Void
    var onOpenFAQ: () -> Void
    var onSignIn: () -> Void
    var onSignOut: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                accountSection
                proStatusSection
                analyticsSection
                languageSection
                supportSection
            }
            .navigationTitle("Settings")
        }
    }

    private var accountSection: some View {
        Section(header: Text("Account")) {
            if subscriptionManager.hasProAccess {
                Button("Sign Out") {
                    onSignOut()
                }
            } else {
                SignInWithAppleButton(.continue) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { _ in
                    onSignIn()
                }
                .frame(height: 44)
            }
        }
    }

    private var proStatusSection: some View {
        Section(header: Text("Dazz Pro")) {
            HStack {
                Text("Status")
                Spacer()
                Text(subscriptionManager.hasProAccess ? "Active" : "Not subscribed")
                    .foregroundColor(subscriptionManager.hasProAccess ? .green : .secondary)
            }
            if !subscriptionManager.hasProAccess {
                Text("Subscribe via the paywall to unlock all camera packs and accessories.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }

    private var analyticsSection: some View {
        Section(header: Text("Analytics")) {
            Toggle(isOn: Binding(
                get: { preferences.analyticsOptIn },
                set: { preferences.setAnalyticsOptIn($0) }
            )) {
                Text("Share anonymous usage analytics")
            }
            .toggleStyle(SwitchToggleStyle(tint: .orange))
            Text("Helps us prioritize new cameras and stability improvements.")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
    }

    private var languageSection: some View {
        Section(header: Text("Language")) {
            Picker("App Language", selection: Binding(
                get: { preferences.selectedLanguage },
                set: { preferences.selectLanguage($0) }
            )) {
                ForEach(AppLanguage.allCases) { language in
                    Text(language.displayName).tag(language)
                }
            }
        }
    }

    private var supportSection: some View {
        Section(header: Text("Support")) {
            Button("Contact Support", action: onContactSupport)
            Button("View FAQ", action: onOpenFAQ)
        }
    }
}

