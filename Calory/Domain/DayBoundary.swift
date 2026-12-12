import Foundation

struct DayBoundary {
    let dayStartHour: Int
    var calendar: Calendar = .current
    
    /// Day-start hour formatted for display, e.g. "4:00" or "04:00".
    var startTimeText: String {
        let time = calendar.date(bySettingHour: dayStartHour, minute: 0, second: 0, of: .now) ?? .now
        return time.formatted(.dateTime.hour(.defaultDigits(amPM: .omitted)).minute())
    }
    
    /// Returns the tracking day that `date` belongs to, as midnight of that day.
    ///
    /// Moments before `startHour` count toward the previous calendar day.
    /// For example, with `startHour = 4`, Dec 12 at 01:30 returns Dec 11.
    func logicalDay(for date: Date) -> Date {
        let calendarDay = calendar.startOfDay(for: date)
        let hour = calendar.component(.hour, from: date)
        
        return hour < dayStartHour ? calendar.date(byAdding: .day, value: -1, to: calendarDay)! : calendarDay
    }
    
    /// True between midnight and the day-start hour, when the logical date lags the calendar date.
    func isLateNight(_ date: Date) -> Bool {
        dayStartHour > 0 && calendar.component(.hour, from: date) < dayStartHour
    }
    
    /// Time range of a logical day, used for querying entries.
    func range(of logicalDay: Date) -> Range<Date> {
        let start = calendar.date(bySettingHour: dayStartHour, minute: 0, second: 0, of: logicalDay)!
        let next = calendar.date(byAdding: .day, value: 1, to: logicalDay)!
        let end = calendar.date(bySettingHour: dayStartHour, minute: 0, second: 0, of: next)!
        
        return start..<end
    }
}
