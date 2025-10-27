import Foundation
import SwiftData


@Model class History {
    var id: UUID
    var date: Date
    var attendees: [Attendee]
    var scrum: DailyScrum?
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        attendees: [Attendee]
    ) {
        self.id = id
        self.date = date
        self.attendees = attendees
    }
}
