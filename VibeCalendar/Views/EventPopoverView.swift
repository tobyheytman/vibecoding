import SwiftUI
import SwiftData

struct EventPopoverView: View {
    let date: Date
    var existingEvent: CalendarEvent?
    let onDismiss: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var title: String = ""
    @State private var startTime: Date = Date()
    @State private var endTime: Date = Date().addingTimeInterval(3600)
    @State private var notes: String = ""

    private var isEditing: Bool { existingEvent != nil }
    /// For edit mode we use the event's start date so the date pickers show the correct day.
    private var effectiveDate: Date {
        existingEvent?.startDate ?? date
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(isEditing ? "Edit Event" : "New Event")
                .font(.system(.headline, design: .default))

            TextField("Title", text: $title)
                .textFieldStyle(.roundedBorder)

            DatePicker("Start", selection: $startTime, displayedComponents: [.date, .hourAndMinute])
            DatePicker("End", selection: $endTime, displayedComponents: [.date, .hourAndMinute])

            TextField("Notes (optional)", text: $notes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2...4)

            HStack {
                if isEditing {
                    Button(role: .destructive) {
                        deleteEvent()
                        onDismiss()
                    } label: {
                        Text("Delete")
                    }
                    .keyboardShortcut(.deleteForward, modifiers: [.command])
                }
                Spacer()
                Button("Cancel") {
                    onDismiss()
                }
                .keyboardShortcut(.cancelAction)

                Button("Save") {
                    saveEvent()
                    onDismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding()
        .frame(width: 300)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(isEditing ? "Edit event" : "New event")
        .onAppear {
            if let event = existingEvent {
                title = event.title
                startTime = event.startDate
                endTime = event.endDate
                notes = event.notes
            } else {
                startTime = combine(date: effectiveDate, time: startTime)
                endTime = startTime.addingTimeInterval(3600)
            }
        }
    }

    private func combine(date: Date, time: Date) -> Date {
        let cal = Calendar.current
        let dateComps = cal.dateComponents([.year, .month, .day], from: date)
        let timeComps = cal.dateComponents([.hour, .minute], from: time)
        var comps = DateComponents()
        comps.year = dateComps.year
        comps.month = dateComps.month
        comps.day = dateComps.day
        comps.hour = timeComps.hour
        comps.minute = timeComps.minute
        return cal.date(from: comps) ?? date
    }

    private func saveEvent() {
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        let start = combine(date: effectiveDate, time: startTime)
        var end = combine(date: effectiveDate, time: endTime)
        if end <= start {
            end = start.addingTimeInterval(3600)
        }

        if let event = existingEvent {
            event.title = trimmed
            event.startDate = start
            event.endDate = end
            event.notes = notes.trimmingCharacters(in: .whitespaces)
        } else {
            let event = CalendarEvent(title: trimmed, startDate: start, endDate: end, notes: notes.trimmingCharacters(in: .whitespaces))
            modelContext.insert(event)
        }
        try? modelContext.save()
    }

    private func deleteEvent() {
        guard let event = existingEvent else { return }
        modelContext.delete(event)
        try? modelContext.save()
    }
}

#Preview {
    EventPopoverView(date: Date()) { }
}
