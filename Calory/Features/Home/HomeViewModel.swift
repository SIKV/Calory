import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    private(set) var foodEntries: [FoodUiModel] = []
    private(set) var dayStartHour: Int = 0
    
    private let appSettings: AppSettings
    private let foodRepository: FoodRepository
    
    init(
        appSettings: AppSettings,
        foodRepository: FoodRepository
    ) {
        self.appSettings = appSettings
        self.foodRepository = foodRepository
        
        self.dayStartHour = appSettings.dayStartHour
    }
    
    func load() async {
        let today = appSettings.logicalDay(for: .now)
        
        do {
            foodEntries = try await foodRepository.fetch(on: today).map(FoodUiModel.init)
        } catch {
            // FIXME: Handle errors.
            foodEntries = []
        }
    }
}
