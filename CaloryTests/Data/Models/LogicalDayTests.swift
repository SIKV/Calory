import Foundation
import Testing
@testable import Calory

struct LogicalDayTests {
    
    // MARK: Helpers
    
    /// Fixed calendar so results never depend on the test machine's settings.
    static func cal(_ timeZone: String = "UTC") -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: timeZone)!
        return c
    }
    
    static func date(_ y: Int, _ mo: Int, _ d: Int, _ h: Int, _ mi: Int = 0, _ c: Calendar = cal()) -> Date {
        c.date(from: DateComponents(year: y, month: mo, day: d, hour: h, minute: mi))!
    }
    
    struct Case: Sendable, CustomTestStringConvertible {
        let y, mo, d, h, mi: Int
        let expected: Int
        var testDescription: String { "\(y)-\(mo)-\(d) \(h):\(mi) → \(expected)" }
    }
    
    // MARK: Boundaries & rollovers (dayStartHour = 4, UTC)
    
    @Test(arguments: [
        Case(y: 2026, mo: 11, d: 16, h: 3,  mi: 59, expected: 2026_11_15), // Just before start.
        Case(y: 2026, mo: 11, d: 16, h: 4,  mi: 0,  expected: 2026_11_16), // Exactly at start.
        Case(y: 2026, mo: 11, d: 16, h: 23, mi: 59, expected: 2026_11_16),
        Case(y: 2026, mo: 11, d: 16, h: 0,  mi: 0,  expected: 2026_11_15), // Midnight.
        Case(y: 2026, mo: 1,  d: 1,  h: 2,  mi: 0,  expected: 2025_12_31), // Year rollover.
        Case(y: 2026, mo: 3,  d: 1,  h: 2,  mi: 0,  expected: 2026_02_28), // Month rollover.
        Case(y: 2028, mo: 3,  d: 1,  h: 2,  mi: 0,  expected: 2028_02_29), // Leap year.
    ])
    func mapsToLogicalDay(_ c: Case) {
        let day = LogicalDay(Self.date(c.y, c.mo, c.d, c.h, c.mi), dayStartHour: 4, calendar: Self.cal())
        #expect(day.rawValue == c.expected)
    }
    
    @Test func dayStartHourZeroIsPlainCalendarDay() {
        let day = LogicalDay(Self.date(2026, 11, 16, 0), dayStartHour: 0, calendar: Self.cal())
        #expect(day.rawValue == 2026_11_16)
    }
    
    // MARK: Time zones

    @Test func sameInstantDiffersByTimeZone() {
        let instant = Self.date(2026, 11, 16, 2)   // 02:00 UTC = 11:00 Tokyo
        #expect(LogicalDay(instant, dayStartHour: 4, calendar: Self.cal("UTC")).rawValue == 2026_11_15)
        #expect(LogicalDay(instant, dayStartHour: 4, calendar: Self.cal("Asia/Tokyo")).rawValue == 2026_11_16)
    }


    // MARK: Comparable

    @Test func ordersAcrossYearBoundary() {
        let a = LogicalDay(Self.date(2026, 12, 31, 12), dayStartHour: 4, calendar: Self.cal())
        let b = LogicalDay(Self.date(2027, 1, 1, 12),   dayStartHour: 4, calendar: Self.cal())
        #expect(a < b)
        #expect([b, a].sorted() == [a, b])
    }
}
