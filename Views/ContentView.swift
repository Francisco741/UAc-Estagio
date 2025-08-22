import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @Environment(\.modelContext) private var context
    @StateObject private var notificationContext = NotificationContext()

    var body: some View {
        TabView(selection: $selectedTab) {
            LiveMatchesView()
                .tabItem { Label("Live", systemImage: "soccerball") }
                .tag(0)
                
            MatchesView()
                .tabItem { Label("Matches", systemImage: "sportscourt") }
                .tag(1)

            CountriesView()
                .tabItem { Label("Leagues", systemImage: "trophy") }
                .tag(2)

            SearchView()
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(3)

            FavoritesView()
                .tabItem { Label("Favorites", systemImage: "star") }
                .tag(4)
        }
        .environmentObject(notificationContext)
        .onAppear {
            Task {
                await notificationContext.requestNotificationPermission()
                await notificationContext.scheduleNotificationsForFavoriteTeams(context: context)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .navigateToTeam)) { notification in
            if let teamId = notification.object as? Int {
                print("Navigate to team: \(teamId)")
            }
        }
        .accentColor(.green)
    }
}

#Preview {
    ContentView()
}
