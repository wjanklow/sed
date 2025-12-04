import SwiftUI
import StoreKit

struct DazzProPlan: Identifiable {
    let id = UUID()
    let product: Product?
    let title: String
    let price: String
    let frequency: String
    let trialText: String?

    static func from(products: [Product]) -> [DazzProPlan] {
        products.map {
            DazzProPlan(
                product: $0,
                title: $0.displayName,
                price: $0.displayPrice,
                frequency: $0.subscription?.subscriptionPeriod.localizedDescription ?? "",
                trialText: $0.subscription?.introductoryOffer?.localizedTrialDescription
            )
        }
    }

    static var placeholderPlans: [DazzProPlan] {
        [
            DazzProPlan(product: nil, title: "Monthly", price: "$4.99", frequency: "Billed monthly", trialText: "3-day free trial"),
            DazzProPlan(product: nil, title: "Yearly", price: "$24.99", frequency: "Billed yearly", trialText: nil)
        ]
    }
}

struct DazzProPaywallView: View {
    let plans: [DazzProPlan]
    let onSubscribe: (Product) -> Void
    let onRestore: () -> Void
    let features: [String]
    let analytics: AnalyticsService?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header
                    featureList
                    planButtons
                    restoreButton
                    legalCopy
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.largeTitle)
                .foregroundColor(.yellow)
            Text("Join Dazz Pro")
                .font(.largeTitle).bold()
            Text("Unlock every camera pack, video profile, and accessory. New drops every month.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
        }
    }

    private var featureList: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(features, id: \.self) { feature in
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text(feature)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var planButtons: some View {
        VStack(spacing: 12) {
            ForEach(plans) { plan in
                Button {
                    if let product = plan.product {
                        analytics?.log(.paywallViewed)
                        onSubscribe(product)
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(plan.title)
                                .font(.headline)
                            Spacer()
                            Text(plan.price)
                                .font(.headline)
                        }
                        Text(plan.frequency)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        if let trial = plan.trialText {
                            Text(trial)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color(UIColor.secondarySystemBackground)))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16).stroke(Color.accentColor, lineWidth: 2)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var restoreButton: some View {
        Button("Restore Purchases") {
            onRestore()
        }
        .font(.subheadline)
        .padding(.top, 8)
    }

    private var legalCopy: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Payment will be charged to your Apple ID account at confirmation of purchase. Subscription automatically renews unless cancelled at least 24 hours before the end of the current period. Manage or cancel in Settings.")
                .font(.caption)
                .foregroundColor(.secondary)
            Text("By subscribing you agree to the Terms and Privacy Policy.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.top, 16)
    }
}

extension Product.SubscriptionPeriod {
    var localizedDescription: String {
        let unitString: String
        switch unit {
        case .day: unitString = period == 1 ? "day" : "days"
        case .week: unitString = period == 1 ? "week" : "weeks"
        case .month: unitString = period == 1 ? "month" : "months"
        case .year: unitString = period == 1 ? "year" : "years"
        @unknown default: unitString = "period"
        }
        return "Billed every \(period) \(unitString)"
    }
}

extension Product.SubscriptionOffer {
    var localizedTrialDescription: String {
        let unitString = period.localizedDescription.replacingOccurrences(of: "Billed every", with: "Free for")
        return unitString
    }
}

