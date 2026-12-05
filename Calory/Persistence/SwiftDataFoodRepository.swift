import Foundation
import SwiftData

@ModelActor
actor SwiftDataFoodRepository: FoodRepository {

    func fetch(on logicalDay: LogicalDay) throws -> [Food] {
        let descriptor = FetchDescriptor<FoodModel>(
            predicate: #Predicate { $0.logicalDay == logicalDay.rawValue },
            sortBy: [SortDescriptor(\.date)]
        )
    
        return try modelContext.fetch(descriptor).map(\.domain)
    }
    
    func add(_ food: Food) throws {
        modelContext.insert(FoodModel(food))
        try modelContext.save()
    
    }
    
    func delete(id: UUID) throws {
        try modelContext.delete(model: FoodModel.self, where: #Predicate { $0.id == id })
        try modelContext.save()
    }
}
