import Foundation
import SwiftData

@Model
final class CalendarEvent {
    var id: UUID
    var title: String
    var startDate: Date
    var endDate: Date
    var notes: String

    init(title: String, startDate: Date, endDate: Date, notes: String = "") {
        self.id = UUID()
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.notes = notes
    }
}
