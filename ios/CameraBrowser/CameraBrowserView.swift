import SwiftUI
import StoreKit

struct CameraBrowserView: View {
    @StateObject private var viewModel: CameraBrowserViewModel
    @EnvironmentObject private var subscriptionManager: SubscriptionManager
    @State private var showingPaywall = false
    @State private var paywallProducts: [Product] = []
    @State private var paywallError: String?
    @State private var isLoadingPaywall = false
    private let gridItems = [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)]

    init(viewModel: CameraBrowserViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Cameras")
                .font(.title).bold()
            tabPicker
            ScrollView {
                LazyVGrid(columns: gridItems, spacing: 16) {
                    ForEach(viewModel.packsForSelectedTab()) { pack in
                        CameraPackCardView(
                            pack: pack,
                            state: viewModel.downloadState(for: pack),
                            primaryAction: { handleCardTap(for: pack) }
                        )
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .overlay(alignment: .bottom) {
            if let message = viewModel.toastMessage {
                ToastBanner(message: message) {
                    viewModel.dismissToast()
                }
                .padding(.bottom, 24)
            }
        }
        .task {
            await viewModel.refreshCatalogIfNeeded()
        }
        .animation(.spring(), value: viewModel.toastMessage)
        .sheet(isPresented: $showingPaywall) {
            PaywallSheet(
                products: paywallProducts,
                isLoading: isLoadingPaywall,
                subscriptionManager: subscriptionManager,
                dismiss: { showingPaywall = false },
                onError: { paywallError = $0 }
            )
        }
        .alert("Paywall Error", isPresented: Binding(get: { paywallError != nil }, set: { _ in paywallError = nil })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(paywallError ?? "")
        }
    }

    private var tabPicker: some View {
        Picker("Camera filter", selection: $viewModel.selectedTab) {
            ForEach(CameraBrowserTab.allCases) { tab in
                Text(tab.title).tag(tab)
            }
        }
        .pickerStyle(.segmented)
    }

    private func handleCardTap(for pack: CameraPack) {
        let state = viewModel.downloadState(for: pack)
        guard canUsePack(pack) else {
            Task { await presentPaywall() }
            return
        }
        switch state {
        case .installed:
            break
        default:
            viewModel.triggerDownload(for: pack)
        }
    }

    private func canUsePack(_ pack: CameraPack) -> Bool {
        guard pack.subscriptionTier == .dazzPro else { return true }
        return subscriptionManager.hasProAccess
    }

    private func presentPaywall() async {
        guard !isLoadingPaywall else { showingPaywall = true; return }
        await MainActor.run {
            showingPaywall = true
            isLoadingPaywall = true
        }
        do {
            let products = try await subscriptionManager.fetchPaywallProducts()
            await MainActor.run {
                paywallProducts = products
                isLoadingPaywall = false
            }
        } catch {
            await MainActor.run {
                paywallError = error.localizedDescription
                isLoadingPaywall = false
            }
        }
    }
}

private struct CameraPackCardView: View {
    let pack: CameraPack
    let state: CameraPackDownloadState
    let primaryAction: () -> Void

    var body: some View {
        Button(action: primaryAction) {
            VStack(alignment: .leading, spacing: 12) {
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: 120)
                        .overlay(
                            Image(systemName: "camera.aperture")
                                .resizable()
                                .scaledToFit()
                                .padding()
                                .foregroundColor(.accentColor)
                        )
                    if pack.subscriptionTier == .dazzPro {
                        LockBadgeView()
                            .padding(8)
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(pack.displayName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(pack.shortDescription)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                downloadStatusView
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(UIColor.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.gray.opacity(0.15), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(pack.displayName), \(state.statusLabel)")
    }

    private var downloadStatusView: some View {
        HStack {
            switch state {
            case .downloading(let progress):
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .frame(maxWidth: .infinity)
            default:
                Text(state.statusLabel)
                    .font(.footnote).bold()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
        }
        .padding(.horizontal, 8)
        .background(
            Capsule().fill(stateBackgroundColor)
        )
    }

    private var stateBackgroundColor: Color {
        switch state {
        case .installed:
            return Color.green.opacity(0.2)
        case .downloading:
            return Color.blue.opacity(0.2)
        case .queued:
            return Color.orange.opacity(0.2)
        case .failed:
            return Color.red.opacity(0.2)
        case .notInstalled:
            return Color.gray.opacity(0.1)
        }
    }
}

private struct LockBadgeView: View {
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "lock.fill")
                .font(.caption)
            Text("Pro")
                .font(.caption).bold()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(Color.black.opacity(0.75))
        .foregroundColor(.white)
        .clipShape(Capsule())
        .accessibilityLabel("Requires Dazz Pro")
    }
}

#if DEBUG
extension CameraBrowserViewModel {
    static var preview: CameraBrowserViewModel {
        let packs = CameraPack.previewData
        return CameraBrowserViewModel(
            packs: packs,
            featuredPackIDs: Set(packs.prefix(3).map(\.id)),
            downloadStates: [
                packs[0].id: .installed,
                packs[1].id: .downloading(0.45),
                packs[2].id: .queued
            ]
        )
    }
}

extension CameraPack {
    static var previewData: [CameraPack] {
        [
            samplePack(slug: "classic-135", name: "Classic 135", mediaType: .photo, tier: .free),
            samplePack(slug: "instant-600", name: "Instant 600", mediaType: .dual, tier: .dazzPro),
            samplePack(slug: "ccd-compact", name: "CCD 90", mediaType: .photo, tier: .free),
            samplePack(slug: "vhs-cam", name: "VHS Cam", mediaType: .video, tier: .dazzPro),
            samplePack(slug: "half-frame", name: "Half Frame 72", mediaType: .photo, tier: .dazzPro)
        ]
    }

    private static func samplePack(
        slug: String,
        name: String,
        mediaType: MediaType,
        tier: SubscriptionTier
    ) -> CameraPack {
        CameraPack(
            slug: slug,
            displayName: name,
            shortDescription: "Retro tones inspired by \(name).",
            mediaType: mediaType,
            filmLUT: .init(name: "\(name) LUT", version: "1.0", resource: "\(slug).cube"),
            grainPreset: .classic,
            lensProfile: .sample(for: mediaType),
            accessorySpecs: [
                AccessorySpec(type: .ndFilter, requiresSubscription: tier == .dazzPro),
                AccessorySpec(type: .compositionGrid, requiresSubscription: false, isDefaultEnabled: true)
            ],
            flashCapabilities: FlashCapabilities.sample(for: mediaType),
            videoProfiles: mediaType == .video || mediaType == .dual ? VideoProfile.allCases : [],
            supportsDoubleExposure: mediaType != .video,
            supportsImport: mediaType != .video,
            rollMetadata: .init(framesPerRoll: 24, requiresManualAdvance: true, labelTemplate: "\(name) – Roll %02d"),
            subscriptionTier: tier,
            assetBundle: .init(bundleId: "packs.\(slug)", approximateSize: 7_000_000),
            iconAssetName: "camera.aperture"
        )
    }
}

private extension LensProfile {
    static func sample(for mediaType: CameraPack.MediaType) -> LensProfile {
        LensProfile(
            kind: .classic135,
            focalLength: mediaType == .video ? 35 : 50,
            aperture: 2.8,
            focusBehavior: mediaType == .video ? .auto : .zone,
            defaultISO: 400,
            defaultShutterSpeed: mediaType == .video ? (1.0 / 60.0) : (1.0 / 125.0),
            distortion: .init(
                vignetteIntensity: 0.35,
                chromaticAberration: 0.2,
                barrelDistortion: 0.1
            )
        )
    }
}

private extension FlashCapabilities {
    static func sample(for mediaType: CameraPack.MediaType) -> FlashCapabilities? {
        guard mediaType != .video else { return nil }
        return FlashCapabilities(
            supportsFlash: true,
            availableGels: [.warmAmber, .coolBlue, .magenta],
            minIntensity: 0.4,
            maxIntensity: 1.0,
            defaultIntensity: 0.8
        )
    }
}

#Preview {
    CameraBrowserView(viewModel: .preview)
        .environmentObject(SubscriptionManager())
}
#endif

private struct PaywallSheet: View {
    let products: [Product]
    let isLoading: Bool
    @ObservedObject var subscriptionManager: SubscriptionManager
    let dismiss: () -> Void
    let onError: (String) -> Void
    let analytics: AnalyticsService?
    @State private var purchaseError: String?

    var body: some View {
        NavigationStack {
            if isLoading && products.isEmpty {
                ProgressView("Loading plans…")
                    .padding()
            } else {
                DazzProPaywallView(
                    plans: products.isEmpty ? DazzProPlan.placeholderPlans : DazzProPlan.from(products: products),
                    onSubscribe: { product in
                        Task {
                            do {
                                try await subscriptionManager.purchase(product)
                                dismiss()
                            } catch {
                                purchaseError = error.localizedDescription
                            }
                        }
                    },
                    onRestore: {
                        Task {
                            do {
                                try await subscriptionManager.restorePurchases()
                                dismiss()
                            } catch {
                                purchaseError = error.localizedDescription
                            }
                        }
                    },
                    features: [
                        "All camera packs + accessories",
                        "Exclusive video profiles",
                        "New drops every month"
                    ],
                    analytics: analytics
                )
            }
        }
        .alert("Purchase Error", isPresented: Binding(get: { purchaseError != nil }, set: { _ in purchaseError = nil })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(purchaseError ?? "")
        }
    }
}

private struct ToastBanner: View {
    let message: String
    let dismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkles")
            Text(message)
                .font(.subheadline)
                .lineLimit(2)
            Spacer()
            Button(action: dismiss) {
                Image(systemName: "xmark")
                    .font(.footnote).bold()
            }
        }
        .padding()
        .background(
            Capsule()
                .fill(Color(UIColor.systemGray6))
                .shadow(radius: 4)
        )
        .padding(.horizontal)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Notification: \(message)")
    }
}

