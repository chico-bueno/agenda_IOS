import SwiftUI
import UserNotifications

@main
struct AgendaApp: App {
    @StateObject private var store = ReminderStore()
    @StateObject private var notificationManager = NotificationManager()

    init() {
        notificationManager.requestAuthorization()
        UNUserNotificationCenter.current().delegate = notificationManager
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(notificationManager)
                .onAppear {
                    notificationManager.reminderStore = store
                    store.scheduleNotifications(using: notificationManager)
                }
        }
    }
}
