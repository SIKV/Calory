import Foundation
import Testing

@testable import Calory

@MainActor
struct DayBoundaryTests {

    // MARK: Helpers

    /// Fixed calendar so results never depend on the test machine's settings.
    private func calendar(_ timeZone: String = "UTC") -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZone)!
        return calendar
    }

    private func date(_ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0, in calendar: Calendar) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
    }

    // MARK: Logical day

    @Test func dayChangesAtTheStartHour() {
        let calendar = calendar()
        let boundary = DayBoundary(dayStartHour: 4, calendar: calendar)

        #expect(boundary.logicalDay(for: date(12, 12, 3, 59, in: calendar)) == date(12, 11, in: calendar))
        #expect(boundary.logicalDay(for: date(12, 12, 4, 0, in: calendar)) == date(12, 12, in: calendar))
    }

    /// The header uses `DayBoundary` while entries use `LogicalDay`, so the two must agree.
    @Test(arguments: [0, 4, 6])
    func agreesWithLogicalDay(dayStartHour: Int) {
        let calendar = calendar()
        let boundary = DayBoundary(dayStartHour: dayStartHour, calendar: calendar)

        for hour in 0...23 {
            let moment = date(3, 1, hour, 30, in: calendar)
            let shownDay = LogicalDay(boundary.logicalDay(for: moment), dayStartHour: 0, calendar: calendar)
            #expect(shownDay == LogicalDay(moment, dayStartHour: dayStartHour, calendar: calendar), "hour \(hour)")
        }
    }

    // MARK: Late night

    @Test func lateNightLastsFromMidnightToTheStartHour() {
        let calendar = calendar()
        let boundary = DayBoundary(dayStartHour: 4, calendar: calendar)

        #expect(!boundary.isLateNight(date(12, 11, 23, 59, in: calendar)))
        #expect(boundary.isLateNight(date(12, 12, 0, 0, in: calendar)))
        #expect(boundary.isLateNight(date(12, 12, 3, 59, in: calendar)))
        #expect(!boundary.isLateNight(date(12, 12, 4, 0, in: calendar)))
    }

    @Test func midnightStartHasNoLateNight() {
        let calendar = calendar()
        let boundary = DayBoundary(dayStartHour: 0, calendar: calendar)

        #expect(!boundary.isLateNight(date(12, 12, 0, 0, in: calendar)))
    }

    // MARK: Range

    @Test func rangeRunsBetweenStartHours() {
        let calendar = calendar()
        let boundary = DayBoundary(dayStartHour: 4, calendar: calendar)

        let range = boundary.range(of: date(12, 31, in: calendar))

        #expect(range.lowerBound == date(12, 31, 4, in: calendar))
        #expect(range.upperBound == calendar.date(byAdding: .hour, value: 24, to: range.lowerBound))
    }

    @Test func rangeIsShorterWhenClocksGoForward() {
        let calendar = calendar("America/New_York")
        let boundary = DayBoundary(dayStartHour: 4, calendar: calendar)

        // Clocks skip from 2:00 to 3:00 on March 8, before that day's 4:00 start.
        let range = boundary.range(of: date(3, 7, in: calendar))

        #expect(range.upperBound == date(3, 8, 4, in: calendar))
        #expect(range.upperBound.timeIntervalSince(range.lowerBound) == 23 * 60 * 60)
    }

    // MARK: Start time text

    @Test func startTimeTextShowsTheStartHour() {
        #expect(DayBoundary(dayStartHour: 4).startTimeText.contains(4.formatted()))
    }
}
