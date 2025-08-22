import SwiftUI
import SwiftData

struct FavoritesView: View {
    @Environment(\.modelContext) private var context: ModelContext
    @EnvironmentObject private var notificationContext: NotificationContext
    @Query(sort: \FavoriteTeam.name) private var favorites: [FavoriteTeam]
    @State private var showNotificationSettings = false
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(favorites, id: \.id) { team in
                    NavigationLink(value: team.id) {
                        HStack(spacing: 12) {
                            TeamLogoPlaceholder(imageUrl: team.logoUrl)
                                .frame(width: 40, height: 40)
                            Text(team.name)
                                .font(.headline)
                        }
                    }
                }
                .onDelete { indexSet in
                    for idx in indexSet {
                        context.delete(favorites[idx])
                    }
                }
            }
            .navigationDestination(for: Int.self) { teamId in
                TeamView(teamId: teamId)
            }
            .navigationTitle("Favorites")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showNotificationSettings.toggle()
                    } label: {
                        Image(systemName: "bell")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                }
            }
            .sheet(isPresented: $showNotificationSettings) {
                NotificationSettingsView()
            }
        }
    }
}
