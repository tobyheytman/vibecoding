import SwiftUI
import SwiftData

struct DayView: View {
    @Binding var displayedDate: Date
    @State private var showNewEventPopover = false
    @State private var eventToEdit: CalendarEvent?
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CalendarEvent.startDate) private var allEvents: [CalendarEvent]

    private let calendar = Calendar.current
    private let hourHeight: CGFloat = 60
    private let timeColumnWidth: CGFloat = 52
    private let minHour = 0
    private let maxHour = 24

    private func eventsForDisplayedDay() -> [CalendarEvent] {
        allEvents.filter { calendar.isDate($0.startDate, inSameDayAs: displayedDate) }
    }

    var body: some View {
        VStack(spacing: 0) {
            dayHeader
            ScrollView {
                HStack(alignment: .top, spacing: 0) {
                    timeColumn
                    dayTimeline
                }
                .frame(minHeight: CGFloat(maxHour - minHour) * hourHeight)
            }
        }
        .padding()
        .popover(isPresented: $showNewEventPopover) {
            EventPopoverView(date: displayedDate.startOfDay) {
                showNewEventPopover = false
            }
        }
        .sheet(item: $eventToEdit) { event in
            EventPopoverView(date: displayedDate.startOfDay, existingEvent: event) {
                eventToEdit = nil
            }
        }
    }

    private var dayHeader: some View {
        HStack {
            Button {
                displayedDate = displayedDate.dateByAdding(days: -1)
            } label: {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Previous day")

            Spacer()

            VStack(alignment: .leading, spacing: 2) {
                Text(displayedDate.accessibilityDateString)
                    .font(.system(.title2, design: .default))
                    .fontWeight(.medium)
                Text(calendar.isDateInToday(displayedDate) ? "Today" : "")
                    .font(.system(.subheadline, design: .default))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                displayedDate = Date()
            } label: {
                Text("Today")
            }
            .buttonStyle(.bordered)

            Button {
                showNewEventPopover = true
            } label: {
                Label("New Event", systemImage: "plus.circle.fill")
            }
            .keyboardShortcut("n", modifiers: .command)

            Button {
                displayedDate = displayedDate.dateByAdding(days: 1)
            } label: {
                Image(systemName: "chevron.right")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Next day")
        }
        .padding(.bottom, 12)
    }

    private var timeColumn: some View {
        VStack(spacing: 0) {
            ForEach(minHour..<maxHour, id: \.self) { hour in
                Text(timeLabel(for: hour))
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .frame(width: timeColumnWidth, height: hourHeight, alignment: .topTrailing)
                    .padding(.top, 4)
            }
        }
    }

    private func timeLabel(for hour: Int) -> String {
        if hour == 0 { return "12 AM" }
        if hour == 12 { return "12 PM" }
        return hour < 12 ? "\(hour) AM" : "\(hour - 12) PM"
    }

    private var dayTimeline: some View {
        ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                ForEach(minHour..<maxHour, id: \.self) { _ in
                    Rectangle()
                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
                        .frame(height: hourHeight)
                }
            }
            .frame(maxWidth: .infinity)

            ForEach(eventsForDisplayedDay()) { event in
                dayEventView(event: event)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func dayEventView(event: CalendarEvent) -> some View {
        let start = event.startDate
        let end = event.endDate
        let startHour = CGFloat(calendar.component(.hour, from: start)) + CGFloat(calendar.component(.minute, from: start)) / 60
        let endHour = CGFloat(calendar.component(.hour, from: end)) + CGFloat(calendar.component(.minute, from: end)) / 60
        let height = max((endHour - startHour) * hourHeight, 36)
        let top = startHour * hourHeight

        return VStack(alignment: .leading, spacing: 4) {
            Text(event.title)
                .font(.system(.body, design: .default))
                .fontWeight(.medium)
                .lineLimit(2)
            Text("\(start.timeString) – \(end.timeString)")
                .font(.system(.caption, design: .default))
                .foregroundStyle(.secondary)
        }
        .padding(10)
        .frame(maxWidth: .infinity, minHeight: height, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.accentColor.opacity(0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(Color.accentColor.opacity(0.4), lineWidth: 1)
                )
        )
        .offset(y: top + 4)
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
    }
}

#Preview {
    DayView(displayedDate: .constant(Date()))
        .frame(width: 500, height: 600)
}
