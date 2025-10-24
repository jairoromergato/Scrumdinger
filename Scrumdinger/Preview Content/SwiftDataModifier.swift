import SwiftUI
import SwiftData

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
