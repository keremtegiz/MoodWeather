import CoreData
import Foundation

/// Lightweight Core Data stack defined in code so we do not depend on a .xcdatamodel file.
final class CoreDataStack {
    static let shared = CoreDataStack()

    private let container: NSPersistentContainer

    var context: NSManagedObjectContext { container.viewContext }

    private init() {
        let model = CoreDataStack.buildModel()
        container = NSPersistentContainer(name: "MoodWeatherModel", managedObjectModel: model)
        container.loadPersistentStores { _, error in
            if let error {
                print("CoreData load error: \(error)")
            }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func saveIfNeeded() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("CoreData save error: \(error)")
        }
    }

    func delete(_ object: NSManagedObject) {
        context.delete(object)
        saveIfNeeded()
    }
}

private extension CoreDataStack {
    static func buildModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let moodEntity = NSEntityDescription()
        moodEntity.name = "MoodEntity"
        moodEntity.managedObjectClassName = NSStringFromClass(MoodEntity.self)

        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = false

        let typeAttr = NSAttributeDescription()
        typeAttr.name = "type"
        typeAttr.attributeType = .stringAttributeType
        typeAttr.isOptional = false

        let noteAttr = NSAttributeDescription()
        noteAttr.name = "note"
        noteAttr.attributeType = .stringAttributeType
        noteAttr.isOptional = true

        let createdAttr = NSAttributeDescription()
        createdAttr.name = "createdAt"
        createdAttr.attributeType = .dateAttributeType
        createdAttr.isOptional = false

        let tempAttr = NSAttributeDescription()
        tempAttr.name = "temperature"
        tempAttr.attributeType = .doubleAttributeType
        tempAttr.isOptional = true

        let conditionAttr = NSAttributeDescription()
        conditionAttr.name = "condition"
        conditionAttr.attributeType = .stringAttributeType
        conditionAttr.isOptional = true

        let iconAttr = NSAttributeDescription()
        iconAttr.name = "icon"
        iconAttr.attributeType = .stringAttributeType
        iconAttr.isOptional = true

        let cityAttr = NSAttributeDescription()
        cityAttr.name = "city"
        cityAttr.attributeType = .stringAttributeType
        cityAttr.isOptional = true

        moodEntity.properties = [
            idAttr,
            typeAttr,
            noteAttr,
            createdAttr,
            tempAttr,
            conditionAttr,
            iconAttr,
            cityAttr
        ]

        model.entities = [moodEntity]
        return model
    }
}

@objc(MoodEntity)
final class MoodEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var type: String
    @NSManaged var note: String?
    @NSManaged var createdAt: Date
    @NSManaged var temperature: NSNumber?
    @NSManaged var condition: String?
    @NSManaged var icon: String?
    @NSManaged var city: String?
}

