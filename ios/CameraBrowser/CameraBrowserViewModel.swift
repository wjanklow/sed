import Foundation
import SwiftUI

enum CameraBrowserTab: String, CaseIterable, Identifiable {
    case featured
    case photo
    case video
    case all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .featured: return "Featured"
        case .photo: return "Photo"
        case .video: return "Video"
        case .all: return "All"
        }
    }
}

enum CameraPackDownloadState: Equatable {
    case notInstalled
    case queued
    case downloading(Double) // 0...1
    case installed
    case failed

    var isActionable: Bool {
        switch self {
        case .installed, .downloading, .queued:
            return false
        case .failed, .notInstalled:
            return true
        }
    }

    var statusLabel: String {
        switch self {
        case .notInstalled:
            return "Install"
        case .queued:
            return "Queued"
        case .downloading(let progress):
            return "Downloading \(Int(progress * 100))%"
        case .installed:
            return "Installed"
        case .failed:
            return "Retry"
        }
    }
}

@MainActor
final class CameraBrowserViewModel: ObservableObject {
    @Published var selectedTab: CameraBrowserTab = .featured
    @Published private(set) var packs: [CameraPack]
    @Published private(set) var downloadStates: [UUID: CameraPackDownloadState]
    @Published private(set) var isRefreshing: Bool = false
    @Published var toastMessage: String?

    private var featuredPackIDs: Set<UUID>
    private var remoteFlags: RemoteFlags = .default
    private let remoteConfig: RemoteConfigProviding
    private let assetDownloader: CameraPackAssetDownloading
    private var hasLoadedCatalog = false

    init(
        remoteConfig: RemoteConfigProviding,
        assetDownloader: CameraPackAssetDownloading,
        packs: [CameraPack] = [],
        featuredPackIDs: Set<UUID> = [],
        downloadStates: [UUID: CameraPackDownloadState] = [:]
    ) {
        self.remoteConfig = remoteConfig
        self.assetDownloader = assetDownloader
        self.packs = packs
        self.featuredPackIDs = featuredPackIDs
        self.downloadStates = downloadStates
    }

    convenience init(
        packs: [CameraPack],
        featuredPackIDs: Set<UUID> = [],
        downloadStates: [UUID: CameraPackDownloadState] = [:]
    ) {
        self.init(
            remoteConfig: RemoteConfigService(),
            assetDownloader: DefaultCameraPackAssetDownloader(),
            packs: packs,
            featuredPackIDs: featuredPackIDs,
            downloadStates: downloadStates
        )
    }

    func packsForSelectedTab() -> [CameraPack] {
        packs(for: selectedTab)
    }

    func packs(for tab: CameraBrowserTab) -> [CameraPack] {
        switch tab {
        case .featured:
            return packs.filter { featuredPackIDs.contains($0.id) }
        case .photo:
            return packs.filter { $0.mediaType == .photo || $0.mediaType == .dual }
        case .video:
            return packs.filter { $0.mediaType == .video || $0.mediaType == .dual }
        case .all:
            return packs
        }
    }

    func downloadState(for pack: CameraPack) -> CameraPackDownloadState {
        downloadStates[pack.id] ?? .notInstalled
    }

    func setDownloadState(_ state: CameraPackDownloadState, for pack: CameraPack) {
        downloadStates[pack.id] = state
    }

    func triggerDownload(for pack: CameraPack) {
        guard downloadState(for: pack).isActionable else { return }
        setDownloadState(.queued, for: pack)
        Task {
            do {
                try await assetDownloader.downloadAssets(for: pack) { [weak self] progress in
                    guard let self else { return }
                    self.setDownloadState(.downloading(progress), for: pack)
                }
                setDownloadState(.installed, for: pack)
                presentToast("\(pack.displayName) installed")
            } catch {
                setDownloadState(.failed, for: pack)
                presentToast("Failed to install \(pack.displayName)")
            }
        }
    }

    func refreshCatalogIfNeeded() async {
        guard !hasLoadedCatalog else { return }
        hasLoadedCatalog = true
        await refreshCatalog()
    }

    func refreshCatalog() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        do {
            let payload = try await remoteConfig.fetchCameraCatalog()
            let previousIDs = Set(packs.map(\.id))
            packs = payload.packs
            featuredPackIDs = payload.featuredPackIDs
            remoteFlags = payload.flags
            if payload.flags.cameraDropsPaused {
                presentToast("Camera drops paused for maintenance")
            }
            let newPacks = payload.packs.filter { !previousIDs.contains($0.id) }
            for pack in newPacks {
                presentToast("\(pack.displayName) now available")
                Task {
                    try? await assetDownloader.prefetchAssets(for: pack)
                }
            }
        } catch {
            presentToast("Unable to refresh camera catalog")
        }
    }

    func dismissToast() {
        toastMessage = nil
    }

    private func presentToast(_ message: String) {
        toastMessage = message
        Task {
            try await Task.sleep(nanoseconds: 3_000_000_000)
            if toastMessage == message {
                toastMessage = nil
            }
        }
    }

    var isPaywallEnabled: Bool {
        remoteFlags.paywallEnabled
    }
}

#if DEBUG
extension CameraBrowserViewModel {
    static var preview: CameraBrowserViewModel {
        CameraBrowserViewModel(
            remoteConfig: MockRemoteConfigService(),
            assetDownloader: DefaultCameraPackAssetDownloader(),
            packs: CameraPack.previewData,
            featuredPackIDs: Set(CameraPack.previewData.prefix(2).map(\.id)),
            downloadStates: [:]
        )
    }
}
#endif

