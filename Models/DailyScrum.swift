import Foundation
import ThemeKit
import SwiftData

@Model class DailyScrum: Identifiable {
    var id: UUID
    var theme: Theme
    @Relationship(deleteRule: .cascade, inverse: \History.scrum)
    var history: [History] = []
    var title: String
    @Relationship(deleteRule: .cascade, inverse: \Attendee.scrum)
    var attendees: [Attendee]
    var lengthInMinutes: Int
    var lengthInMinutesAsDouble: Double {
        get {
            Double(lengthInMinutes)
        }
        set {
            lengthInMinutes = Int(newValue)
        }
    }
    init(id: UUID = UUID(), title: String, attendees: [String], lengthInMinutes: Int, theme: Theme) {
        self.id = id
        self.title = title
        self.attendees = attendees.map { Attendee(name: $0) }
        self.lengthInMinutes = lengthInMinutes
        self.theme = theme
    }
    
    static var emptyScrum: DailyScrum {
        DailyScrum(title: "", attendees: [], lengthInMinutes: 5, theme: .sky)
    }
}
