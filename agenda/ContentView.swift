import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: ReminderStore
    @EnvironmentObject private var notificationManager: NotificationManager

    @State private var showingSheet = false
    @State private var editingReminder: Reminder? = nil

    var body: some View {
        NavigationView {
            List {
                if store.reminders.isEmpty {
                    Text("Nenhum lembrete cadastrado")
                        .foregroundColor(.secondary)
                }

                ForEach(store.reminders) { reminder in
                    ReminderRow(reminder: reminder)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingReminder = reminder
                        }
                }
                .onDelete { offsets in
                    store.remove(at: offsets, using: notificationManager)
                }
            }
            .navigationTitle("Agenda")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingSheet = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingSheet) {
                AddEditReminderView(reminder: nil) { reminder in
                    store.add(reminder, using: notificationManager)
                    showingSheet = false
                }
            }
            .sheet(item: $editingReminder) { reminder in
                AddEditReminderView(reminder: reminder) { updated in
                    store.update(updated, using: notificationManager)
                    editingReminder = nil
                }
            }
        }
    }
}

private struct ReminderRow: View {
    let reminder: Reminder

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(reminder.title)
                    .font(.headline)
                Text(reminder.formattedDate)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundColor(reminder.isCompleted ? .green : .gray)
        }
        .padding(.vertical, 6)
    }
}

private struct AddEditReminderView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var date: Date
    private let reminderID: UUID?
    let onSave: (Reminder) -> Void

    init(reminder: Reminder?, onSave: @escaping (Reminder) -> Void) {
        _title = State(initialValue: reminder?.title ?? "")
        _date = State(initialValue: reminder?.date ?? Date())
        reminderID = reminder?.id
        self.onSave = onSave
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Lembrete")) {
                    TextField("Descrição", text: $title)
                }

                Section(header: Text("Data e horário")) {
                    DatePicker("Quando", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }
            }
            .navigationTitle(reminderID == nil ? "Novo lembrete" : "Editar lembrete")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        let reminder = Reminder(id: reminderID ?? UUID(), title: title.trimmingCharacters(in: .whitespacesAndNewlines), date: date)
                        onSave(reminder)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
