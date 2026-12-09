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
        let today = LogicalDay(.now, dayStartHour: 4) // FIXME: Use value from settings.
        
        do {
            foodEntries = try await foodRepository.fetch(on: today)
        } catch {
            // FIXME: Handle errors.
            foodEntries = []
        }
        todayDate = "Placeholder" // FIXME: Show real data.
    }
}
