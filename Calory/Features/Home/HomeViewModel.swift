import Foundation
import Observation
import UIKit

@MainActor
@Observable
final class HomeViewModel {
    private(set) var totals: TotalsUiModel = .zero
    private(set) var foodEntries: [FoodUiModel] = []
    private(set) var dayStartHour: Int = 0
    private(set) var appVersion: String = ""
    
    var showFeedbackError = false
    var showError = false
    
    private static let privacyPolicyURL = URL(string: "https://github.com/SIKV/Calory/blob/main/PRIVACY.md")!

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
        self.appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }
    
    func observe() async {
        let today = appSettings.logicalDay(for: .now)
        
        do {
            for try await foods in foodRepository.foods(on: today) {
                self.totals = TotalsUiModel(
                    kcal: foods.reduce(0) { $0 + $1.kcal },
                    entries: foods.count,
                    protein: foods.reduce(0) { $0 + $1.protein },
                    fat: foods.reduce(0) { $0 + $1.fat },
                    carbs: foods.reduce(0) { $0 + $1.carbs },
                    grams: foods.reduce(0) { $0 + $1.grams }
                )
                
                self.foodEntries = foods
                    .map(FoodUiModel.init)
            }
        } catch {
            showError = true
        }
    }

    func deleteFood(id: UUID) async {
        do {
            try await foodRepository.delete(id: id)
        } catch {
            showError = true
        }
    }
    
    func sendFeedback() async {
        showFeedbackError = await !feedbackService.sendGmailFeedbacklWithFallback()
    }
    
    func openPrivacyPolicy() async {
        guard await UIApplication.shared.open(Self.privacyPolicyURL) else {
            showError = true
            return
        }
    }

    func copyFeedbackEmail() {
        feedbackService.copyFeedbackEmail()
    }
    
    func getFeedbackEmail() -> String {
        return feedbackService.feedbackEmail
    }
}
