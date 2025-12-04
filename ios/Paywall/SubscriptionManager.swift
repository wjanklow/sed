import Foundation
import StoreKit

@MainActor
final class SubscriptionManager: ObservableObject {
    @Published private(set) var currentEntitlement: Product?
    @Published private(set) var status: Product.SubscriptionInfo.Status?

    private var updates: Task<Void, Never>?

    init() {
        updates = listenForTransactions()
    }

    deinit {
        updates?.cancel()
    }

    func loadEntitlements() async throws {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if let product = try await Product.products(for: [transaction.productID]).first {
                currentEntitlement = product
            }
        }
    }

    func purchase(_ product: Product) async throws {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            if case .verified(let transaction) = verification {
                await transaction.finish()
                currentEntitlement = product
            }
        case .userCancelled, .pending:
            break
        @unknown default:
            break
        }
    }

    func restorePurchases() async throws {
        try await AppStore.sync()
        try await loadEntitlements()
    }

    func fetchPaywallProducts() async throws -> [Product] {
        try await Product.products(for: SubscriptionManager.productIdentifiers)
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard case .verified(let transaction) = result else { continue }
                await transaction.finish()
                let products = try? await Product.products(for: [transaction.productID])
                if let product = products?.first {
                    await MainActor.run {
                        self?.currentEntitlement = product
                    }
                }
            }
        }
    }

    static let productIdentifiers = [
        "dazz.pro.monthly",
        "dazz.pro.yearly"
    ]

    var hasProAccess: Bool {
        currentEntitlement != nil
    }
}

