import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    private(set) var foodEntries: [Food] = []
    private(set) var todayDate = ""
    
    private let foodRepository: FoodRepository
    
    init(foodRepository: FoodRepository) {
        self.foodRepository = foodRepository
    }
    
    func load() async {
        let today = LogicalDay(.now, dayStartHour: 4) // TODO: Fix.
        
        do {
            foodEntries = try await foodRepository.fetch(on: today)
        } catch {
            // TODO: Fix.
            foodEntries = []
        }
        todayDate = "Placeholder" // TODO: Fix.
    }
}
