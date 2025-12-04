import Foundation

protocol CameraPackAssetDownloading {
    func downloadAssets(for pack: CameraPack, progress: @escaping (Double) -> Void) async throws
    func prefetchAssets(for pack: CameraPack) async throws
}

final class DefaultCameraPackAssetDownloader: CameraPackAssetDownloading {
    func downloadAssets(for pack: CameraPack, progress: @escaping (Double) -> Void) async throws {
        try await simulateDownload(for: pack, progress: progress)
    }

    func prefetchAssets(for pack: CameraPack) async throws {
        try await simulateDownload(for: pack, progress: { _ in })
    }

    private func simulateDownload(for pack: CameraPack, progress: @escaping (Double) -> Void) async throws {
        let steps = max(2, min(10, pack.assetBundle.approximateSize / 1_000_000))
        for step in 1...steps {
            try await Task.sleep(nanoseconds: 150_000_000)
            await MainActor.run {
                progress(Double(step) / Double(steps))
            }
        }
    }
}

