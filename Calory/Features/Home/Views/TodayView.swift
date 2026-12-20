import SwiftUI

struct TodayView: View {
    @Environment(Router.self) private var router
    
    private let dayStartHour: Int
    
    init(dayStartHour: Int) {
        self.dayStartHour = dayStartHour
    }
    
    var body: some View {
        // Re-renders every minute so the hint appears/dissapears at the right times
        TimelineView(.everyMinute) { context in
            let boundary = DayBoundary(dayStartHour: dayStartHour)
            let now = context.date
            let day = boundary.logicalDay(for: now)
            
            HStack(spacing: Spacing.s) {
                Text(day, format: .dateTime.month(.abbreviated).day().year())
                
                if boundary.isLateNight(now) {
                    Text(.commonDotDelimiter)
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: .iconMoon)
                            .imageScale(.small)
                        Text(.homeTodayEnds(hour: boundary.startTimeText))
                    }
                    .foregroundStyle(.indigo)
                    .onTapGesture {
                        router.push(.settings)
                    }
                }
            }
            .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    TodayView(
        dayStartHour: 0
    )
}
