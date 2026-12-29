import Foundation
import Testing

@testable import Calory

@MainActor
struct AppSettingsTests {

    /// Runs `body` with an empty defaults suite and removes the suite afterwards.
    private func withDefaults(_ body: (UserDefaults) -> Void) {
        let name = "CaloryTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defer { defaults.removePersistentDomain(forName: name) }
        body(defaults)
    }

    @Test func startsAtMidnightByDefault() {
        withDefaults { defaults in
            #expect(AppSettings(defaults: defaults).dayStartHour == 0)
        }
    }

    @Test func dayStartHourIsRestored() {
        withDefaults { defaults in
            AppSettings(defaults: defaults).dayStartHour = 4

            #expect(AppSettings(defaults: defaults).dayStartHour == 4)
        }
    }

    @Test(arguments: [(-1, 0), (0, 0), (6, 6), (7, 0)])
    func storedHourOutsideTheAllowedRangeIsIgnored(stored: Int, expected: Int) {
        withDefaults { defaults in
            defaults.set(stored, forKey: DayStartSetting.key)

            #expect(AppSettings(defaults: defaults).dayStartHour == expected)
        }
    }

    @Test func logicalDayUsesTheDayStartHour() {
        withDefaults { defaults in
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = .gmt
            let date = calendar.date(from: DateComponents(year: 2026, month: 11, day: 16, hour: 3))!
            let settings = AppSettings(defaults: defaults)

            #expect(settings.logicalDay(for: date, calendar: calendar) == LogicalDay(2026_11_16))

            settings.dayStartHour = 4
            #expect(settings.logicalDay(for: date, calendar: calendar) == LogicalDay(2026_11_15))
        }
    }
}
