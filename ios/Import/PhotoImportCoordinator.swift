import Foundation
import UIKit

struct ImportResult {
    let roll: RollMetadata
}

@MainActor
final class PhotoImportCoordinator {
    private let importManager: PhotoImportManager
    private let rollStore: RollStore
    private let reprocessQueue: ReprocessQueue
    private let qaService: ReprocessQAService

    init(
        importManager: PhotoImportManager,
        rollStore: RollStore,
        reprocessQueue: ReprocessQueue,
        qualityChecker: ReprocessQualityChecker = ReprocessQualityChecker()
    ) {
        self.importManager = importManager
        self.rollStore = rollStore
        self.reprocessQueue = reprocessQueue
        self.qaService = ReprocessQAService(queue: reprocessQueue, checker: qualityChecker)
    }

    func importPhotos(for pack: CameraPack, from controller: UIViewController, completion: @escaping (Result<ImportResult, PhotoImportError>) -> Void) {
        guard pack.supportsImport else {
            completion(.failure(.unsupportedFormat))
            return
        }

        importManager.presentPicker(from: controller) { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                switch result {
                case .success(let urls):
                    do {
                        let roll = try self.createRoll(for: pack, urls: urls)
                        completion(.success(ImportResult(roll: roll)))
                    } catch {
                        completion(.failure(.failedToLoad))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }

    private func createRoll(for pack: CameraPack, urls: [URL]) throws -> RollMetadata {
        let rollID = UUID()
        let captures: [CaptureMetadata] = urls.map { url in
            let captureID = UUID()
            let metadata = CaptureMetadata(
                id: captureID,
                iso: pack.lensProfile.defaultISO,
                shutterSpeed: pack.lensProfile.defaultShutterSpeed,
                accessoryIDs: [],
                imageURL: url,
                gridEnabled: false,
                gridStyle: .ruleOfThirds,
                frameOverlay: .clean
            )
            reprocessQueue.enqueue(
                rollID: rollID,
                captureID: captureID,
                sourceURL: url,
                baselineResource: pack.filmLUT.resource
            )
            return metadata
        }
        let metadata = RollMetadata(
            id: rollID,
            cameraPackID: pack.id,
            createdAt: Date(),
            accessoryIDs: [],
            negativeURL: urls.first ?? URL(fileURLWithPath: "/dev/null"),
            thumbnailURL: urls.first ?? URL(fileURLWithPath: "/dev/null"),
            captures: captures
        )
        try rollStore.createRoll(metadata: metadata, captureCount: captures.count)
        return metadata
    }
}

