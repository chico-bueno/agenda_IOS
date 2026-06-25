import Foundation

struct Reminder: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var date: Date
    var isCompleted: Bool

    init(id: UUID = UUID(), title: String, date: Date, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.date = date
        self.isCompleted = isCompleted
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

final class ReminderStore: ObservableObject {
    @Published private(set) var reminders: [Reminder] = []
    private let saveURL: URL

    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        saveURL = documents.appendingPathComponent("reminders.json")
        load()
    }

    func add(_ reminder: Reminder, using manager: NotificationManager) {
        reminders.append(reminder)
        save()
        manager.scheduleNotification(for: reminder)
    }

    func update(_ reminder: Reminder, using manager: NotificationManager) {
        if let index = reminders.firstIndex(where: { $0.id == reminder.id }) {
            reminders[index] = reminder
            save()
            manager.scheduleNotification(for: reminder)
        }
    }

    func remove(at offsets: IndexSet, using manager: NotificationManager) {
        for index in offsets {
            manager.removeNotification(for: reminders[index])
        }
        reminders.remove(atOffsets: offsets)
        save()
    }

    func remove(id: UUID) {
        guard let index = reminders.firstIndex(where: { $0.id == id }) else { return }
        reminders.remove(at: index)
        save()
    }

    func scheduleNotifications(using manager: NotificationManager) {
        reminders.forEach { manager.scheduleNotification(for: $0) }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: saveURL.path) else {
            reminders = []
            return
        }

        do {
            let data = try Data(contentsOf: saveURL)
            reminders = try JSONDecoder().decode([Reminder].self, from: data)
        } catch {
            reminders = []
            print("Falha ao carregar lembretes: \(error)")
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(reminders)
            try data.write(to: saveURL, options: [.atomicWrite])
        } catch {
            print("Falha ao salvar lembretes: \(error)")
        }
    }
}
