import Foundation
import Testing
@testable import Calory

@MainActor
struct HomeViewModelTests {
    private final class Clock {
        var now: Date
        init(_ now: Date) { self.now = now }
    }
    
    private func date(day: Int, hour: Int, minute: Int = 0) -> Date {
        Calendar.current.date(
            from: DateComponents(year: 2026, month: 11, day: day, hour: hour, minute: minute)
        )!
    }
    
    private func food(on date: Date, kcal: Double, settings: AppSettings) -> Food {
        Food(
            id: UUID(), date: date, logicalDay: settings.logicalDay(for: date), name: "",
            grams: 100, kcal: kcal, protein: 0, fat: 0, carbs: 0
        )
    }
    
    @Test func showsNewDayEntriesAfterMidnight() async throws {
        let settings = makeTestSettings()
        let repository = FakeFoodRepository()
        let clock = Clock(date(day: 16, hour: 23, minute: 59))
        try await repository.add(food(on: clock.now, kcal: 300, settings: settings))
        
        let viewModel = HomeViewModel(
            appSettings: settings, foodRepository: repository,
            feedbackService: FeedbackService(), now: { clock.now }
        )
        await viewModel.observe()
        #expect(viewModel.foodEntries.map(\.kcal) == ["300"])
        
        clock.now = date(day: 17, hour: 0, minute: 1)
        try await repository.add(food(on: clock.now, kcal: 77, settings: settings))
        viewModel.refreshDay()
        await viewModel.observe()
        
        #expect(viewModel.logicalDay == LogicalDay(2026_11_17))
        #expect(viewModel.foodEntries.map(\.kcal) == ["77"])
    }
    
    @Test func followsDayStartSetting() {
        let settings = makeTestSettings()
        let now = date(day: 17, hour: 1)
        let viewModel = HomeViewModel(
            appSettings: settings, foodRepository: FakeFoodRepository(),
            feedbackService: FeedbackService(), now: { now }
        )
        
        settings.dayStartHour = 4
        viewModel.refreshDay()
        
        #expect(viewModel.dayStartHour == 4)
        #expect(viewModel.logicalDay == LogicalDay(2026_11_16))
    }
}
