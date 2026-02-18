import SwiftUI
import SwiftData

/// Shows events for a single day with list, Add, and Edit/Delete.
struct DayEventsPopoverView: View {
    let date: Date
    let events: [CalendarEvent]
    let onDismiss: () -> Void
    let onEventSaved: () -> Void

    @State private var eventToEdit: CalendarEvent?
    @State private var showNewEvent = false
    @Environment(\.modelContext) private var modelContext

    private let calendar = Calendar.current
    private var sortedEvents: [CalendarEvent] {
        events.sorted { $0.startDate < $1.startDate }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(date.accessibilityDateString)
                    .font(.system(.headline, design: .default))
                Spacer()
                Button("New Event") {
                    showNewEvent = true
                }
                .keyboardShortcut("n", modifiers: [])
            }
            .padding(.bottom, 8)

            if sortedEvents.isEmpty {
                Text("No events")
                    .font(.system(.body, design: .default))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                List {
                    ForEach(sortedEvents) { event in
                        Button {
                            eventToEdit = event
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(event.title)
                                        .font(.system(.body, design: .default))
                                        .fontWeight(.medium)
                                    Text("\(event.startDate.timeString) – \(event.endDate.timeString)")
                                        .font(.system(.caption, design: .default))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.plain)
            }
        }
        .padding()
        .frame(width: 320, height: min(400, CGFloat(max(1, sortedEvents.count)) * 56 + 80))
        .accessibilityLabel("Events for \(date.accessibilityDateString)")
        .sheet(isPresented: $showNewEvent) {
            EventPopoverView(date: date.startOfDay) {
                showNewEvent = false
                onEventSaved()
            }
        }
        .sheet(item: $eventToEdit) { event in
            EventPopoverView(date: date.startOfDay, existingEvent: event) {
                eventToEdit = nil
                onEventSaved()
            }
        }
    }
}

// CalendarEvent is not Identifiable by default for sheet(item:); use id.
extension CalendarEvent: Identifiable {}

#Preview {
    DayEventsPopoverView(date: Date(), events: [], onDismiss: {}, onEventSaved: {})
}
