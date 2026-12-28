import Foundation

let privacyPolicyURL = "https://github.com/SIKV/Calory/blob/main/PRIVACY.md"

/// "4:00 AM" / "04:00", following the user's locale.
func label(for hour: Int) -> String {
    let calendar = Calendar.current
    let year = calendar.component(.year, from: .now)
    // Clocks don't change on January 1, so every hour exists that day.
    let date =
        calendar.date(
            from: DateComponents(year: year, month: 1, day: 1, hour: hour)
        ) ?? .now
    return date.formatted(date: .omitted, time: .shortened)
}
