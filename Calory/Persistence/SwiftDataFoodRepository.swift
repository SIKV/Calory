import Foundation
import SwiftData

@ModelActor
actor SwiftDataFoodRepository: FoodRepository {

    nonisolated func foods(on logicalDay: LogicalDay) -> AsyncThrowingStream<[Food], Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    let saves = NotificationCenter.default.notifications(named: ModelContext.didSave)
                    continuation.yield(try await self.load(logicalDay))
                    for await _ in saves {
                        continuation.yield(try await self.load(logicalDay))
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }
    
    func add(_ food: Food) throws {
        modelContext.insert(FoodModel(food))
        try saveOrRollback()
    }
    
    func delete(id: UUID) throws {
        var descriptor = FetchDescriptor<FoodModel>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        
        guard let model = try modelContext.fetch(descriptor).first else { return }
        
        modelContext.delete(model)
        try saveOrRollback()
    }
    
    /// Drops pending changes when saving fails, so a retry can't apply them twice.
    private func saveOrRollback() throws {
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }
    
    private func load(_ logicalDay: LogicalDay) throws -> [Food] {
        let descriptor = FetchDescriptor<FoodModel>(
            predicate: #Predicate { $0.logicalDay == logicalDay.rawValue },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        
        return try modelContext.fetch(descriptor)
            .map(\.domain)
    }
}
