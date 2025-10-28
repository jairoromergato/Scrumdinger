import SwiftUI
import SwiftData
import ThemeKit

struct DetailEditView: View {
    // ENTRA opcional; no forces crear aquí
    @State var scrum: DailyScrum
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var attendeeName = ""
    
    private let isCreatingScrum: Bool
    
    init(scrum: DailyScrum?) {
        self.scrum = scrum ?? .emptyScrum
        self.isCreatingScrum = (scrum == nil)
    }
    
    var body: some View {
        Form {
            Section("Información de reunion") {
                TextField("Title", text: $scrum.title)
                HStack {
                    Slider(value: $scrum.lengthInMinutesAsDouble, in: 5...50, step: 1) { Text("Length") }
                        .accessibilityValue("\(Int(scrum.lengthInMinutesAsDouble)) minutes")
                    Spacer()
                    Text("\(Int(scrum.lengthInMinutesAsDouble)) minutes")
                        .accessibilityHidden(true)
                }
                ThemePicker(selection: $scrum.theme)
            }
            
            Section("Asistentes") {
                ForEach(scrum.attendees, id: \.id) { person in
                    Text(person.name)
                }
                .onDelete { indices in
                    for i in indices {
                        let p = scrum.attendees[i]
                        context.delete(p)
                    }
                    scrum.attendees.remove(atOffsets: indices)
                }
                
                HStack {
                    TextField("Nuevo asistente", text: $attendeeName)
                    Button {
                        guard !attendeeName.isEmpty else { return }
                        let person = Attendee(name: attendeeName)
                        scrum.attendees.append(person) // insertar en la relación basta
                        attendeeName = ""
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .accessibilityLabel("Agregar asistentes")
                    }
                    .disabled(attendeeName.isEmpty)
                    .animation(.spring, value: attendeeName.isEmpty)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancelar") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") {
                    saveEdits()
                    dismiss()
                }
            }
        }
    }
    
    private func saveEdits() {
        do {
            context.insert(scrum)
            try context.save()
            print("💛 saved")
            let all = try? context.fetch(FetchDescriptor<DailyScrum>())
            print("💛 now: \(all?.count ?? -1)")
        } catch {
            assertionFailure("Error guardando: \(error)")
        }
    }
}
struct DetailEditView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            // Crear/editar nuevo: pásalo como nil y la vista lo crea en .task
            DetailEditView(scrum: nil)
        }
        .prepareForPreviews()
    }
}
