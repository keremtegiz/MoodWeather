import CoreData
import Foundation

protocol MoodRepositoryProtocol {
    func fetchMoods() -> [MoodItem]
    func addMood(type: MoodType, note: String?, weather: WeatherSnapshot?)
    func deleteMood(id: UUID)
}

final class MoodRepository: MoodRepositoryProtocol {
    private let stack: CoreDataStack

    init(stack: CoreDataStack = .shared) {
        self.stack = stack
    }

    func fetchMoods() -> [MoodItem] {
        let request = NSFetchRequest<MoodEntity>(entityName: "MoodEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        do {
            let results = try stack.context.fetch(request)
            return results.compactMap { entity in
                guard let type = MoodType(rawValue: entity.type) else { return nil }
                let weather: WeatherSnapshot?
                if let temp = entity.temperature?.doubleValue,
                   let condition = entity.condition,
                   let icon = entity.icon,
                   let city = entity.city {
                    weather = WeatherSnapshot(temperature: temp, condition: condition, icon: icon, city: city)
                } else {
                    weather = nil
                }
                return MoodItem(
                    id: entity.id,
                    type: type,
                    note: entity.note ?? "",
                    createdAt: entity.createdAt,
                    weather: weather
                )
            }
        } catch {
            print("Fetch moods failed: \(error)")
            return []
        }
    }

    func addMood(type: MoodType, note: String?, weather: WeatherSnapshot?) {
        let entity = MoodEntity(context: stack.context)
        entity.id = UUID()
        entity.type = type.rawValue
        entity.note = note
        entity.createdAt = Date()
        if let weather {
            entity.temperature = NSNumber(value: weather.temperature)
            entity.condition = weather.condition
            entity.icon = weather.icon
            entity.city = weather.city
        }
        stack.saveIfNeeded()
    }

    func deleteMood(id: UUID) {
        let request = NSFetchRequest<MoodEntity>(entityName: "MoodEntity")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        do {
            let results = try stack.context.fetch(request)
            results.forEach { stack.context.delete($0) }
            stack.saveIfNeeded()
        } catch {
            print("Delete mood failed: \(error)")
        }
    }

    func deleteAll() {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "MoodEntity")
        let batchDelete = NSBatchDeleteRequest(fetchRequest: request)
        do {
            try stack.context.execute(batchDelete)
            stack.saveIfNeeded()
        } catch {
            print("Delete all moods failed: \(error)")
        }
    }
}

