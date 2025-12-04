import Foundation
import SwiftUI
import UIKit

@MainActor
final class GalleryViewModel: ObservableObject {
    @Published private(set) var rolls: [RollMetadata] = []
    @Published var importErrorMessage: String?

    private let rollStore: RollStore
    private let cameraPack: CameraPack
    private let importCoordinator: PhotoImportCoordinator?

    init(rollStore: RollStore, cameraPack: CameraPack, importCoordinator: PhotoImportCoordinator? = nil) {
        self.rollStore = rollStore
        self.cameraPack = cameraPack
        self.importCoordinator = importCoordinator
    }

    func loadRolls() {
        do {
            rolls = try rollStore.rolls(for: cameraPack.id)
        } catch {
            rolls = []
        }
    }

    func importPhotos(from controller: UIViewController) {
        guard let importCoordinator else {
            importErrorMessage = "Import not configured."
            return
        }

        importCoordinator.importPhotos(for: cameraPack, from: controller) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let importResult):
                rolls.append(importResult.roll)
            case .failure(let error):
                importErrorMessage = "Import failed: \(error)"
            }
        }
    }
}

