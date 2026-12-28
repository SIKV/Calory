import Foundation

@testable import Calory

final class FakeFoodRepository: FoodRepository, @unchecked Sendable {
    struct SaveError: Error {}

    private let failsOnAdd: Bool
    private let lock = NSLock()
    private var _added: [Food] = []

    init(failsOnAdd: Bool = false) {
        self.failsOnAdd = failsOnAdd
    }

    var added: [Food] {
        lock.withLock { _added }
    }

    func foods(on logicalDay: LogicalDay) -> AsyncThrowingStream<[Food], Error> {
        let matching = added.filter { $0.logicalDay == logicalDay }
        return AsyncThrowingStream { continuation in
            continuation.yield(matching)
            continuation.finish()
        }
    }

    func add(_ entry: Food) async throws {
        if failsOnAdd { throw SaveError() }
        lock.withLock { _added.append(entry) }
    }

    func delete(id: UUID) async throws {
        lock.withLock { _added.removeAll { $0.id == id } }
    }
}

/// Settings backed by an empty, throwaway defaults suite.
@MainActor
func makeTestSettings() -> AppSettings {
    AppSettings(defaults: UserDefaults(suiteName: "CaloryTests.\(UUID().uuidString)")!)
}
