import SwiftUI
import SwiftData

@main
struct ScrumdingerApp: App {
    @State var modelContext: ModelContext?
    
    var body: some Scene {
        WindowGroup {
            Group {
                if let modelContext {
                    ScrumsView()
                        .environment(\.modelContext, modelContext)
                } else {
                    ProgressView()
                }
            }
            .task {
                if modelContext == nil {
                    initModelContext()
                }
            }
        }
    }
    
    @MainActor
    func initModelContext() {
        do {
            let container = try ModelContainer(
                for: DailyScrum.self, History.self, Attendee.self,
                configurations: .init(isStoredInMemoryOnly: false)
            )
            
            let context = ModelContext(container)
            modelContext = context
            
            let all = try context.fetch(FetchDescriptor<DailyScrum>())
            
            if all.isEmpty {
                print("💛 no daily scrums")
            } else {
                all.enumerated().forEach {
                    print("💛 Scrum \($0): \($1.title)")
                    if $1.attendees.isEmpty {
                        print("\t💛 - No attendees")
                    } else {
                        print("\t💛 Attendees:")
                        $1.attendees.forEach {
                            print("\t\t💛 \($0.name)")
                        }
                    }
                }
            }
        } catch {
            print("💛 error \(error)")
        }
    }
}
