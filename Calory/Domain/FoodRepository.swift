import Foundation

nonisolated protocol FoodRepository: Sendable {
    func foods(on logicalDay: LogicalDay) -> AsyncThrowingStream<[Food], Error>
    func add(_ entry: Food) async throws
    func delete(id: UUID) async throws
}
