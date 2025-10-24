import SwiftUI
import SwiftData

@Model
class Attendee: Identifiable {
    let id: UUID
    var name: String
    var scrum: DailyScrum?
    
    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}
