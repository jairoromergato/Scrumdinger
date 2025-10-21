import SwiftUI


struct DetailEditView: View {
    @Binding var scrum: DailyScrum
    let saveEdits: (DailyScrum) -> Void
    @State private var attendeesName = ""
    @Environment(\.dismiss) private var dismiss

    
    var body: some View {
        Form {
            Section(header: Text("Meeting Info")) {
                TextField("Title", text: $scrum.title)
                HStack {
                    Slider(value: $scrum.lengInMinuteAsDouble, in: 5...50, step: 1) {
                        Text ("Length")
                            .accessibilityValue("\(scrum.lengthInMinutes) minutes")
                    }
                    Spacer()
                    Text("\(scrum.lengthInMinutes) minute")
                        .accessibilityHidden(true)
                }
                ThemePicker(selection: $scrum.theme)
            }
            Section(header: Text ("Attendees")) {
                ForEach(scrum.attendees) { attendees in
                    Text( attendees.name)
                }
                .onDelete { indices in
                    scrum.attendees.remove(atOffsets: indices)
                    
                }
                HStack {
                    TextField ("New Attendees", text: $attendeesName)
                    Button(
                        action: {
                            withAnimation {
                                let attendee = DailyScrum.Attendee(name: attendeesName)
                                scrum.attendees.append(attendee)
                                attendeesName = ""
                            }
                        }
                    ) {
                        Image(systemName: "plus.circle.fill")
                            .accessibilityLabel("add Attendees")
                    }
                    .disabled(attendeesName.isEmpty)
                    .animation(.spring, value: attendeesName.isEmpty)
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
                    saveEdits(scrum)
                    dismiss()
                }
            }
        }
    }
}


#Preview {
    DetailEditView(
        scrum: .constant(DailyScrum.sampleData[0]),
        saveEdits: { _ in }
    )
}
