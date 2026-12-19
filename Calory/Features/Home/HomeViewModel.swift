import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    private(set) var totals: TotalsUiModel = .zero
    private(set) var foodEntries: [FoodUiModel] = []
    private(set) var dayStartHour: Int = 0
    
    var showFeedbackError = false
    
    private let appSettings: AppSettings
    private let foodRepository: FoodRepository
    private let feedbackService: FeedbackService
    
    init(
        appSettings: AppSettings,
        foodRepository: FoodRepository,
        feedbackService: FeedbackService
    ) {
        self.appSettings = appSettings
        self.foodRepository = foodRepository
        self.feedbackService = feedbackService
        
        self.dayStartHour = appSettings.dayStartHour
    }
    
    func load() async {
        let today = appSettings.logicalDay(for: .now)
        
        do {
            let foodList = try await foodRepository.fetch(on: today)
            
            totals = TotalsUiModel(
                kcal: foodList.reduce(0) { $0 + $1.kcal },
                entries: foodList.count,
                protein: foodList.reduce(0) { $0 + $1.protein },
                fat: foodList.reduce(0) { $0 + $1.fat },
                carbs: foodList.reduce(0) { $0 + $1.carbs },
                grams: foodList.reduce(0) { $0 + $1.grams }
            )
            
            foodEntries = foodList.map(FoodUiModel.init)
        } catch {
            // FIXME: Handle errors.
            foodEntries = []
        }
    }
    
    func sendFeedback() async {
        showFeedbackError = await !feedbackService.sendGmailFeedbacklWithFallback()
    }
    
    func copyFeedbackEmail() {
        feedbackService.copyFeedbackEmail()
    }
    
    func getFeedbackEmail() -> String {
        return feedbackService.feedbackEmail
    }
}
