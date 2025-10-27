import SwiftUI
import SwiftData
import ThemeKit

struct DetailEditView: View {
    // ENTRA opcional; no forces crear aquí
    let scrum: DailyScrum?
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    // Estado editable “suave”, independiente del modelo
    @State private var attendeeName = ""
    @State private var title: String
    @State private var lengthInMinutesAsDouble: Double
    @State private var theme: Theme
    
    // Referencia al modelo “real” una vez hay contexto
    @State private var scrumRef: DailyScrum?
    private let isCreatingScrum: Bool
    
    init(scrum: DailyScrum?) {
        self.scrum = scrum
        self.isCreatingScrum = (scrum == nil)
        
        // Carga valores iniciales desde el opcional si existe
        _title = State(initialValue: scrum?.title ?? "")
        _lengthInMinutesAsDouble = State(initialValue: scrum?.lengthInMinutesAsDouble ?? 5)
        _theme = State(initialValue: scrum?.theme ?? .sky)
    }
    
    var body: some View {
        Form {
            Section("Información de reunion") {
                TextField("Title", text: $title)
                HStack {
                    Slider(value: $lengthInMinutesAsDouble, in: 5...50, step: 1) { Text("Length") }
                        .accessibilityValue("\(Int(lengthInMinutesAsDouble)) minutes")
                    Spacer()
                    Text("\(Int(lengthInMinutesAsDouble)) minutes")
                        .accessibilityHidden(true)
                }
                ThemePicker(selection: $theme)
            }
            
            Section("Asistentes") {
                if let scrumRef {
                    ForEach(scrumRef.attendees, id: \.id) { person in
                        Text(person.name)
                    }
                    .onDelete { indices in
                        for i in indices {
                            let p = scrumRef.attendees[i]
                            context.delete(p)
                        }
                        scrumRef.attendees.remove(atOffsets: indices)
                    }
                    
                    HStack {
                        TextField("Nuevo asistente", text: $attendeeName)
                        Button {
                            guard !attendeeName.isEmpty else { return }
                            let person = Attendee(name: attendeeName)
                            scrumRef.attendees.append(person) // insertar en la relación basta
                            attendeeName = ""
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .accessibilityLabel("Agregar asistentes")
                        }
                        .disabled(attendeeName.isEmpty)
                        .animation(.spring, value: attendeeName.isEmpty)
                    }
                } else {
                    // Mientras se crea el modelo
                    Text("Preparando datos…")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .task {
            // Aquí SÍ hay modelContext. Crea si venías en “crear nuevo”.
            if isCreatingScrum, scrumRef == nil {
                let new = DailyScrum(title: title,
                                     attendees: [],
                                     lengthInMinutes: Int(lengthInMinutesAsDouble),
                                     theme: theme)
                context.insert(new)
                scrumRef = new
            } else if scrumRef == nil {
                // caso edición: fija la referencia al existente
                scrumRef = scrum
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
                .disabled( scrumRef == nil)
            }
        }
    }
    
    private func saveEdits() {
        guard let scrumRef else { return }
        let id = scrumRef.id 
        scrumRef.title = title
        scrumRef.lengthInMinutesAsDouble = lengthInMinutesAsDouble
        scrumRef.theme = theme
        do {
            try context.save()
            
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
