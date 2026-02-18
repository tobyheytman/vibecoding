import SwiftUI

enum ViewMode: String, CaseIterable {
    case month
    case week
    case day

    var title: String {
        rawValue.capitalized
    }
}

struct ContentView: View {
    @State private var selectedMode: ViewMode = .month
    /// Single source of truth: month view shows month containing this date; week/day show this week/day.
    @State private var displayedDate: Date = Date()

    var body: some View {
        NavigationSplitView {
            SidebarView(selectedMode: $selectedMode, displayedDate: $displayedDate)
        } detail: {
            Group {
                switch selectedMode {
                case .month:
                    CalendarGridView(displayedMonth: $displayedDate)
                case .week:
                    WeekView(displayedDate: $displayedDate)
                case .day:
                    DayView(displayedDate: $displayedDate)
                }
            }
            .frame(minWidth: 400, minHeight: 300)
        }
    }
}

#Preview {
    ContentView()
}
