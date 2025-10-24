import SwiftUI

struct NewScrumSheet: View {
    @State private var newScrum = DailyScrum.emptyScrum
    let scrums: [DailyScrum]
    
    var body: some View {
        NavigationStack {
            DetailEditView(scrum: newScrum)
        }
    }
}


#Preview {
    NewScrumSheet(scrums: DailyScrum.sampleData)
}
