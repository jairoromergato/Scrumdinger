import SwiftUI
import ThemeKit

struct DetailEditView: View {
    let scrum: DailyScrum
    
    @State private var attendeeName = ""
    @State private var title: String
    @State private var lengthInMinutesAsDouble: Double
    private var attendees: [Attendee]{
        scrum.attendees
    }
    @State private var theme: Theme
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    
    private let isCreatingScrum: Bool


    init(scrum: DailyScrum?) {
        let scrumToEdit: DailyScrum
        if let scrum {
            scrumToEdit = scrum
            isCreatingScrum = false
        } else {
            scrumToEdit = DailyScrum(title: "", attendees: [], lengthInMinutes: 5, theme: .sky)
            isCreatingScrum = true
        }

        
        self.scrum = scrumToEdit
        self._title = State(initialValue: scrumToEdit.title)
        self._lengthInMinutesAsDouble = State(initialValue: scrumToEdit.lengthInMinutesAsDouble)
        self._theme = State(initialValue: scrumToEdit.theme)
    }
    
    var body: some View {
        Form {
            Section(header: Text("Meeting Info")) {
                TextField("Title", text: $title)
                HStack {
                    Slider(value: $lengthInMinutesAsDouble, in: 5...50, step: 1) {
                        Text ("Length")
                            .accessibilityValue("\(scrum.lengthInMinutes) minutes")
                    }
                    Spacer()
                    Text("\(scrum.lengthInMinutes) minute")
                        .accessibilityHidden(true)
                }
                ThemePicker(selection: $theme)
            }
            Section(header: Text ("Attendees")) {
                ForEach(scrum.attendees, id: \.id) { attendees in
                    Text( attendees.name)
                }
                .onDelete { indices in
                    scrum.attendees.remove(atOffsets: indices)
                    
                }
                HStack {
                    TextField ("New Attendees", text: $attendeeName)
                    Button(
                        action: {
                                let attendee = Attendee(name: attendeeName)
                            context.insert(attendee)
                                scrum.attendees.append(attendee)
                                attendeeName = ""
                        }
                    ) {
                        Image(systemName: "plus.circle.fill")
                            .accessibilityLabel("add Attendees")
                    }
                    .disabled(attendeeName.isEmpty)
                    .animation(.spring, value: attendeeName.isEmpty)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    saveEdits()
                    dismiss()
                }
            }
        }
    }
    
    private func saveEdits() {
        scrum.title = title
        scrum.lengthInMinutesAsDouble = lengthInMinutesAsDouble
        scrum.attendees = attendees
        scrum.theme = theme


        if isCreatingScrum {
            context.insert(scrum)
        }


        try? context.save()
    }
}


#Preview {
    DetailEditView(scrum: DailyScrum.sampleData[0])
        .prepareForPreviews()
}
