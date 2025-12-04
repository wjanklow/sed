import Foundation

struct CameraCatalogPayload: Sendable {
    let packs: [CameraPack]
    let featuredPackIDs: Set<UUID>
    let flags: RemoteFlags
}

struct RemoteFlags: Codable, Sendable {
    let paywallEnabled: Bool
    let analyticsEnabled: Bool
    let cameraDropsPaused: Bool
    let safetyMessage: String?

    static let `default` = RemoteFlags(
        paywallEnabled: true,
        analyticsEnabled: true,
        cameraDropsPaused: false,
        safetyMessage: nil
    )
}

protocol RemoteConfigProviding {
    func fetchCameraCatalog() async throws -> CameraCatalogPayload
}

final class RemoteConfigService: RemoteConfigProviding {
    private let endpoint: URL?
    private let session: URLSession

    init(endpoint: URL? = nil, session: URLSession = .shared) {
        self.endpoint = endpoint
        self.session = session
    }

    func fetchCameraCatalog() async throws -> CameraCatalogPayload {
        guard let endpoint else {
            return fallbackPayload()
        }

        do {
            let (data, _) = try await session.data(from: endpoint)
            let response = try JSONDecoder().decode(CameraCatalogResponse.self, from: data)
            return CameraCatalogPayload(
                packs: response.packs,
                featuredPackIDs: Set(response.featuredPackIDs),
                flags: response.flags ?? .default
            )
        } catch {
            return fallbackPayload()
        }
    }

    private func fallbackPayload() -> CameraCatalogPayload {
        let packs = CameraPack.previewData
        return CameraCatalogPayload(
            packs: packs,
            featuredPackIDs: Set(packs.prefix(3).map(\.id)),
            flags: .default
        )
    }
}

private struct CameraCatalogResponse: Decodable {
    let featuredPackIDs: [UUID]
    let packs: [CameraPack]
    let flags: RemoteFlags?
}

#if DEBUG
struct MockRemoteConfigService: RemoteConfigProviding {
    func fetchCameraCatalog() async throws -> CameraCatalogPayload {
        let packs = CameraPack.previewData
        return CameraCatalogPayload(
            packs: packs,
            featuredPackIDs: Set(packs.prefix(2).map(\.id)),
            flags: .default
        )
    }
}
#endif

