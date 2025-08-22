import SwiftUI
import SwiftData

@main
struct ScoreSyncApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(
                    for: [FavoriteTeam.self]
                )
                .onAppear {
                    setupNotifications()
                }
        }
        
    }
    func setupNotifications() {
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }
    
}
