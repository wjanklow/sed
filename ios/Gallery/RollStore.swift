import Foundation
import CoreData

enum GridStyle: String, Codable {
    case ruleOfThirds
    case goldenRatio
}

enum FrameOverlayStyle: String, Codable, CaseIterable, Identifiable {
    case clean
    case film
    case instant

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .clean: return "Clean"
        case .film: return "Film"
        case .instant: return "Instant"
        }
    }
}

struct CaptureMetadata: Codable, Identifiable, Hashable {
    let id: UUID
    let iso: Int
    let shutterSpeed: Double
    let accessoryIDs: [UUID]
    let imageURL: URL
    let gridEnabled: Bool
    let gridStyle: GridStyle
    let frameOverlay: FrameOverlayStyle
}

struct RollMetadata: Identifiable, Hashable {
    let id: UUID
    let cameraPackID: UUID
    let createdAt: Date
    let accessoryIDs: [UUID]
    let negativeURL: URL
    let thumbnailURL: URL
    let captures: [CaptureMetadata]
}

final class RollStore {
    private let container: NSPersistentContainer

    init(name: String = "RollStore") {
        container = NSPersistentContainer(name: name)
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Failed to load CoreData stack: \(error)")
            }
        }
    }

    func createRoll(metadata: RollMetadata, captureCount: Int) throws {
        let context = container.viewContext
        let roll = RollEntity(context: context)
        roll.id = metadata.id
        roll.cameraPackID = metadata.cameraPackID
        roll.createdAt = metadata.createdAt
        roll.accessoryIDs = metadata.accessoryIDs
        roll.negativeURL = metadata.negativeURL
        roll.thumbnailURL = metadata.thumbnailURL
        roll.captureCount = Int32(captureCount)
        roll.capturesData = try JSONEncoder().encode(metadata.captures)
        try context.save()
    }

    func rolls(for cameraPackID: UUID) throws -> [RollMetadata] {
        let context = container.viewContext
        let request: NSFetchRequest<RollEntity> = RollEntity.fetchRequest()
        request.predicate = NSPredicate(format: "cameraPackID == %@", cameraPackID as CVarArg)
        let results = try context.fetch(request)
        return results.map {
            let captures = (try? JSONDecoder().decode([CaptureMetadata].self, from: $0.capturesData ?? Data())) ?? []
            return RollMetadata(
                id: $0.id ?? UUID(),
                cameraPackID: $0.cameraPackID ?? UUID(),
                createdAt: $0.createdAt ?? Date(),
                accessoryIDs: $0.accessoryIDs ?? [],
                negativeURL: $0.negativeURL ?? URL(fileURLWithPath: ""),
                thumbnailURL: $0.thumbnailURL ?? URL(fileURLWithPath: ""),
                captures: captures
            )
        }
    }
}

