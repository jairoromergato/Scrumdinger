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
                    await initModelContext()
                }
            }
        }
    }
    
    func initModelContext() async {
        let container = try! ModelContainer(
            for: DailyScrum.self,
            configurations: .init(isStoredInMemoryOnly: true)
        )
        
        modelContext = await container.mainContext
        
        
        let scrums = (try? modelContext!.fetch(FetchDescriptor<DailyScrum>())) ?? []
        
        scrums.forEach {
            print("🥰 \($0.title)")
            print("🥰 \($0.attendees.c)")
        }
    }
}


/*
 
 @MainActor
 struct SwiftDataModifier: ViewModifier {
 func body(content: Content) -> some View {
 content
 .modelContainer(Self.makeSharedContext())
 }
 
 @MainActor
 static func makeSharedContext() -> ModelContainer {
 let container = try! ModelContainer(
 for: DailyScrum.self,
 configurations: .init(isStoredInMemoryOnly: true)
 )
 DailyScrum.sampleData.forEach { container.mainContext.insert($0) }
 return container
 }
 }
 
 extension View {
 @MainActor
 func prepareForPreviews() -> some View {
 self.modifier(SwiftDataModifier())
 }
 }
 
 */
