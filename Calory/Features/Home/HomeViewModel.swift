import Foundation
import Observation
import UIKit

@MainActor
@Observable
final class HomeViewModel {
    private(set) var totals: TotalsUiModel = .zero
    private(set) var foodEntries: [FoodUiModel] = []
    /// The day whose entries are shown. Kept current by `trackCurrentDay()`.
    private(set) var logicalDay: LogicalDay
    private(set) var appVersion: String = ""
    
    var showFeedbackError = false
    var showError = false
    
    private let appSettings: AppSettings
    private let foodRepository: FoodRepository
    private let feedbackService: FeedbackService
    private let now: () -> Date
    
    var dayStartHour: Int { appSettings.dayStartHour }
    
    init(
        appSettings: AppSettings,
        foodRepository: FoodRepository,
        feedbackService: FeedbackService,
        now: @escaping () -> Date = { .now }
    ) {
        self.appSettings = appSettings
        self.foodRepository = foodRepository
        self.feedbackService = feedbackService
        self.now = now
        self.logicalDay = appSettings.logicalDay(for: now())
        self.appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }
    
    /// Moves to the current logical day, if it changed.
    func refreshDay() {
        let today = appSettings.logicalDay(for: now())
        if today != logicalDay {
            logicalDay = today
        }
    }
    
    /// Refreshes the day at the start of every minute until cancelled.
    func trackCurrentDay() async {
        while !Task.isCancelled {
            refreshDay()
            let elapsed = now().timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 60)
            try? await Task.sleep(for: .seconds(60 - elapsed))
        }
    }
    
    /// Observes the entries of `logicalDay`. Restart it when `logicalDay` changes.
    func observe() async {
        do {
            for try await foods in foodRepository.foods(on: logicalDay) {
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
        guard let url = URL(string: privacyPolicyURL),
              await UIApplication.shared.open(url) else {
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
