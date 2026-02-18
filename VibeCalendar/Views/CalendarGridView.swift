import SwiftUI
import SwiftData

struct CalendarGridView: View {
    @Binding var displayedMonth: Date
    @State private var selectedDay: IdentifiableDate?
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CalendarEvent.startDate) private var allEvents: [CalendarEvent]

    private let calendar = Calendar.current
    private var weekdaySymbols: [String] {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        let symbols = formatter.shortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        if first == 0 { return symbols }
        return Array(symbols[first...]) + Array(symbols[..<first])
    }

    private var eventsInMonth: [CalendarEvent] {
        let start = displayedMonth.startOfMonth
        let end = displayedMonth.endOfMonth
        return allEvents.filter { $0.startDate >= start && $0.startDate <= end }
    }

    private func events(for date: Date) -> [CalendarEvent] {
        eventsInMonth.filter { calendar.isDate($0.startDate, inSameDayAs: date) }
    }

    var body: some View {
        VStack(spacing: 0) {
            monthHeader
            weekdayHeader
            monthGrid
        }
        .padding()
        .popover(item: $selectedDay) { wrapper in
            DayEventsPopoverView(
                date: wrapper.date,
                events: events(for: wrapper.date),
                onDismiss: { selectedDay = nil },
                onEventSaved: { }
            )
        }
    }

    private var monthHeader: some View {
        HStack {
            Button {
                displayedMonth = displayedMonth.dateByAdding(months: -1)
            } label: {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.leftArrow, modifiers: .command)
            .accessibilityLabel("Previous month")

            Spacer()

            Text(monthYearTitle)
                .font(.system(.title2, design: .default))
                .fontWeight(.medium)
                .accessibilityLabel("\(monthYearTitle)")

            Spacer()

            Button {
                displayedMonth = Date()
            } label: {
                Text("Today")
            }
            .buttonStyle(.bordered)
            .keyboardShortcut("t", modifiers: .command)

            Button {
                displayedMonth = displayedMonth.dateByAdding(months: 1)
            } label: {
                Image(systemName: "chevron.right")
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.rightArrow, modifiers: .command)
            .accessibilityLabel("Next month")
        }
        .padding(.vertical, 8)
    }

    private var monthYearTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: displayedMonth)
    }

    private var weekdayHeader: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
            ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(.system(.caption, design: .default))
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.bottom, 4)
    }

    private var monthGrid: some View {
        let days = displayedMonth.daysInMonth()
        let offset = displayedMonth.firstWeekdayOffset()
        let totalCells = offset + days
        let rows = (totalCells + 6) / 7

        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
            ForEach(0..<(rows * 7), id: \.self) { index in
                if index < offset {
                    Color.clear
                        .frame(minHeight: 64)
                } else {
                    let day = index - offset + 1
                    if day <= days {
                        dayCell(day: day)
                    } else {
                        Color.clear
                            .frame(minHeight: 64)
                    }
                }
            }
        }
    }

    private func dayCell(day: Int) -> some View {
        let date = calendar.date(bySetting: .day, value: day, of: displayedMonth.startOfMonth) ?? displayedMonth
        let isToday = calendar.isDateInToday(date)
        let dayEvents = events(for: date)

        return Button {
            selectedDay = IdentifiableDate(id: date)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(day)")
                    .font(.system(.body, design: .default))
                    .fontWeight(isToday ? .semibold : .regular)
                    .foregroundStyle(isToday ? .white : .primary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if !dayEvents.isEmpty {
                    HStack(spacing: 2) {
                        ForEach(dayEvents.prefix(3)) { event in
                            Circle()
                                .fill(.accent)
                                .frame(width: 5, height: 5)
                        }
                        if dayEvents.count > 3 {
                            Text("+\(dayEvents.count - 3)")
                                .font(.system(.caption2))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding(6)
            .frame(minHeight: 64, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isToday ? Color.accentColor : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(day), \(monthYearTitle). \(dayEvents.count) events.")
        .accessibilityHint("Double-click to view or add events for this day.")
    }
}

// Wrapper so we can use .popover(item:) with Date
struct IdentifiableDate: Identifiable {
    let id: Date
    var date: Date { id }
}

#Preview {
    CalendarGridView(displayedMonth: .constant(Date()))
        .frame(width: 500, height: 400)
}
