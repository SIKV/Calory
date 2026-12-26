import Foundation
@testable import Calory

actor FakeFoodRepository: FoodRepository {
    struct SaveError: Error {}
    
    private let failsOnAdd: Bool
    private(set) var added: [Food] = []
    
    init(failsOnAdd: Bool = false) {
        self.failsOnAdd = failsOnAdd
    }
    
    nonisolated func foods(on logicalDay: LogicalDay) -> AsyncThrowingStream<[Food], Error> {
        AsyncThrowingStream { continuation in
            Task {
                continuation.yield(await added.filter { $0.logicalDay == logicalDay })
                continuation.finish()
            }
        }
    }
    
    func add(_ entry: Food) throws {
        if failsOnAdd { throw SaveError() }
        added.append(entry)
    }
    
    func delete(id: UUID) {
        added.removeAll { $0.id == id }
    }
}

/// Settings backed by an empty, throwaway defaults suite.
@MainActor
func makeTestSettings() -> AppSettings {
    AppSettings(defaults: UserDefaults(suiteName: "CaloryTests.\(UUID().uuidString)")!)
}
