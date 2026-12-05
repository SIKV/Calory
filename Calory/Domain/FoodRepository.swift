import Foundation

nonisolated protocol FoodRepository: Sendable {
    func fetch(on logicalDay: LogicalDay) async throws -> [Food]
    func add(_ entry: Food) async throws
    func delete(id: UUID) async throws
}
