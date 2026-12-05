import Foundation

/// The day as `yyyyMMdd` (e.g. `2026_11_16`).
///
/// This is usually the calendar day of `date`, but not always: the app's
/// day starts at `dayStartHour`, not at midnight.
nonisolated struct LogicalDay: Hashable, Comparable, Codable {
    let rawValue: Int // yyyyMMdd
    
    init(_ rawValue: Int) {
        self.rawValue = rawValue
    }
    
    init(_ date: Date, dayStartHour: Int, calendar: Calendar = .current) {
        precondition((0...23).contains(dayStartHour), "dayStartHour must be 0...23, got \(dayStartHour)")
        
        var d = date
        
        if calendar.component(.hour, from: d) < dayStartHour {
            d = calendar.date(byAdding: .day, value: -1, to: d)!
        }
        
        let c = calendar.dateComponents([.year, .month, .day], from: d)
        rawValue = c.year! * 10_000 + c.month! * 100 + c.day!
    }
    
    static func < (a: Self, b: Self) -> Bool {
        a.rawValue < b.rawValue
    }
}
