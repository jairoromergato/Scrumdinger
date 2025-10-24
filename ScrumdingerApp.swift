import SwiftUI

@main
struct ScrumdingerApp: App {
    
    var body: some Scene {
        WindowGroup {
            ScrumsView()
        }
        .modelContainer(for: [DailyScrum.self, History.self, Attendee.self])
    }
}
