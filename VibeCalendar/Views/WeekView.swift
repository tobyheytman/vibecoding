import SwiftUI
import SwiftData

struct WeekView: View {
    @Binding var displayedDate: Date
    @State private var selectedDay: IdentifiableDate?
    @State private var eventToEdit: CalendarEvent?
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CalendarEvent.startDate) private var allEvents: [CalendarEvent]

    private let calendar = Calendar.current
    private let hourHeight: CGFloat = 48
    private let timeColumnWidth: CGFloat = 44
    private let minHour = 0
    private let maxHour = 24

    private var weekdaySymbols: [String] {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        let symbols = formatter.shortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        if first == 0 { return symbols }
        return Array(symbols[first...]) + Array(symbols[..<first])
    }

    private var weekDates: [Date] {
        displayedDate.datesInWeek()
    }

    private func eventsInWeek() -> [CalendarEvent] {
        let start = displayedDate.startOfWeek
        let end = displayedDate.endOfWeek
        return allEvents.filter { $0.startDate <= end && $0.endDate >= start }
    }

    private func events(for date: Date) -> [CalendarEvent] {
        eventsInWeek().filter { calendar.isDate($0.startDate, inSameDayAs: date) }
    }

    var body: some View {
        VStack(spacing: 0) {
            weekNavigationHeader
            weekHeader
            ScrollView([.vertical, .horizontal], showsIndicators: true) {
                HStack(alignment: .top, spacing: 0) {
                    timeColumn
                    weekGrid
                }
                .frame(minWidth: 700, minHeight: CGFloat(maxHour - minHour) * hourHeight)
            }
        }
        .padding()
        .popover(item: $selectedDay) { wrapper in
            EventPopoverView(date: wrapper.date) {
                selectedDay = nil
            }
        }
        .sheet(item: $eventToEdit) { event in
            EventPopoverView(date: event.startDate.startOfDay, existingEvent: event) {
                eventToEdit = nil
            }
        }
    }

    private var weekNavigationHeader: some View {
        HStack {
            Button {
                displayedDate = displayedDate.dateByAdding(weeks: -1)
            } label: {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Previous week")

            Spacer()

            Text(displayedDate.startOfWeek.shortDateString + " – " + displayedDate.endOfWeek.shortDateString)
                .font(.system(.subheadline, design: .default))
                .foregroundStyle(.secondary)

            Spacer()

            Button {
                displayedDate = Date()
            } label: {
                Text("Today")
            }
            .buttonStyle(.bordered)

            Button {
                displayedDate = displayedDate.dateByAdding(weeks: 1)
            } label: {
                Image(systemName: "chevron.right")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Next week")
        }
        .padding(.vertical, 6)
    }

    private var weekHeader: some View {
        HStack(spacing: 0) {
            Color.clear
                .frame(width: timeColumnWidth, height: 32)

            ForEach(Array(weekDates.enumerated()), id: \.offset) { index, date in
                let isToday = calendar.isDateInToday(date)
                Button {
                    selectedDay = IdentifiableDate(id: date)
                } label: {
                    VStack(spacing: 2) {
                        Text(weekdaySymbols[index])
                            .font(.system(.caption, design: .default))
                            .foregroundStyle(.secondary)
                        Text("\(calendar.component(.day, from: date))")
                            .font(.system(.body, design: .default))
                            .fontWeight(isToday ? .semibold : .regular)
                            .foregroundStyle(isToday ? .white : .primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(isToday ? Color.accentColor : Color.clear)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 8)
    }

    private var timeColumn: some View {
        VStack(spacing: 0) {
            ForEach(minHour..<maxHour, id: \.self) { hour in
                Text(timeLabel(for: hour))
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .frame(width: timeColumnWidth, height: hourHeight, alignment: .topTrailing)
                    .padding(.top, 2)
            }
        }
    }

    private func timeLabel(for hour: Int) -> String {
        if hour == 0 { return "12 AM" }
        if hour == 12 { return "12 PM" }
        return hour < 12 ? "\(hour) AM" : "\(hour - 12) PM"
    }

    private var weekGrid: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(weekDates.enumerated()), id: \.offset) { _, date in
                weekDayColumn(date: date)
            }
        }
    }

    private func weekDayColumn(date: Date) -> some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                ForEach(minHour..<maxHour, id: \.self) { _ in
                    Rectangle()
                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
                        .frame(height: hourHeight)
                }
            }
            .frame(maxWidth: .infinity)

            ForEach(events(for: date)) { event in
                weekEventView(event: event, date: date)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func weekEventView(event: CalendarEvent, date: Date) -> some View {
        let start = event.startDate
        let end = event.endDate
        let startHour = CGFloat(calendar.component(.hour, from: start)) + CGFloat(calendar.component(.minute, from: start)) / 60
        let endHour = CGFloat(calendar.component(.hour, from: end)) + CGFloat(calendar.component(.minute, from: end)) / 60
        let height = max((endHour - startHour) * hourHeight, 20)
        let top = startHour * hourHeight

        return VStack(alignment: .leading, spacing: 2) {
            Text(event.title)
                .font(.system(.caption, design: .default))
                .fontWeight(.medium)
                .lineLimit(2)
                .truncationMode(.tail)
            Text("\(start.timeString) – \(end.timeString)")
                .font(.system(.caption2, design: .default))
                .foregroundStyle(.secondary)
        }
        .padding(6)
        .frame(maxWidth: .infinity, minHeight: height, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.accentColor.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(Color.accentColor.opacity(0.5), lineWidth: 1)
                )
        )
        .padding(.horizontal, 2)
        .offset(y: top + 2)
        .contentShape(Rectangle())
        .onTapGesture {
            eventToEdit = event
        }
        .contextMenu {
            Button("Edit") {
                eventToEdit = event
            }
            Button("Delete", role: .destructive) {
                modelContext.delete(event)
                try? modelContext.save()
            }
        }
        .accessibilityLabel("\(event.title), \(start.timeString) to \(end.timeString)")
    }
}

#Preview {
    WeekView(displayedDate: .constant(Date()))
        .frame(width: 800, height: 500)
}
