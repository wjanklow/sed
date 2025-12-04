import Foundation
import CoreData

@objc(RollEntity)
final class RollEntity: NSManagedObject {
    @NSManaged var id: UUID?
    @NSManaged var cameraPackID: UUID?
    @NSManaged var createdAt: Date?
    @NSManaged var accessoryIDs: [UUID]?
    @NSManaged var negativeURL: URL?
    @NSManaged var thumbnailURL: URL?
    @NSManaged var captureCount: Int32
    @NSManaged var capturesData: Data?
}

extension RollEntity {
    @nonobjc class func fetchRequest() -> NSFetchRequest<RollEntity> {
        NSFetchRequest<RollEntity>(entityName: "RollEntity")
    }
}

