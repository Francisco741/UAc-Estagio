import SwiftUI
import SwiftData
import UserNotifications


class NotificationContext: ObservableObject {
    private let service: TeamMatchesServiceFetchable
    private let center = UNUserNotificationCenter.current()
    @Published var isAuthorized = false
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    
    init(service: TeamMatchesServiceFetchable = TeamMatchesService(client: APIClient(session: .shared))) {
        self.service = service
        checkAuthorizationStatus()
    }
    
    convenience init() {
        self.init(service: TeamMatchesService(client: APIClient(session: .shared)))
    }
    
    func requestNotificationPermission() async {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            await MainActor.run {
                self.isAuthorized = granted
            }
            await checkAuthorizationStatus()
        } catch {
            print("Error requesting notification permission: \(error)")
        }
    }
    
    private func checkAuthorizationStatus() {
        Task {
            let settings = await center.notificationSettings()
            await MainActor.run {
                self.authorizationStatus = settings.authorizationStatus
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func scheduleNotificationsForFavoriteTeams(context: ModelContext) async {
        guard isAuthorized else {
            print("Notifications not authorized")
            return
        }
        
        center.removeAllPendingNotificationRequests()
        
        let descriptor = FetchDescriptor<FavoriteTeam>()
        guard let favoriteTeams = try? context.fetch(descriptor) else {
            print("Failed to fetch favorite teams")
            return
        }
        
        for team in favoriteTeams {
            await scheduleNextMatchNotification(for: team)
        }
    }
    
    private func scheduleNextMatchNotification(for team: FavoriteTeam) async {
        do {
            let nextFixtures = try await service.fetchNextFixtures(team: team.id, count: 1)
            
            guard let nextFixture = nextFixtures.first else {
                print("No next match found for team: \(team.name)")
                return
            }
            
            let nextMatch = parseFixtureData(nextFixture)
            
            let content = UNMutableNotificationContent()
            content.title = NSLocalizedString("Upcoming Match", comment: "Notification title for upcoming match")
            content.body = createNotificationBody(for: nextMatch, teamName: team.name)
            content.sound = .default
            content.badge = 1
            
            content.userInfo = [
                "teamId": team.id,
                "matchId": nextMatch.id,
                "homeTeam": nextMatch.homeTeam,
                "awayTeam": nextMatch.awayTeam
            ]
            
            let matchDate = nextMatch.date
            let notificationDate = Calendar.current.date(byAdding: .hour, value: -1, to: matchDate)
            
            guard let notificationDate = notificationDate,
                  notificationDate > Date() else {
                print("Match is too soon or has already started: \(team.name)")
                return
            }
            
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: notificationDate),
                repeats: false
            )
            
            let request = UNNotificationRequest(
                identifier: "next_match_\(team.id)",
                content: content,
                trigger: trigger
            )
            
            try await center.add(request)
            print("Scheduled notification for \(team.name) match on \(matchDate)")
            
        } catch {
            print("Error scheduling notification for team \(team.name): \(error)")
        }
    }
    
    private func parseFixtureData(_ r: FixturesAPIModel.Response) -> Match {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        let fixtureDate = dateFormatter.date(from: r.fixture.date ?? "") ?? Date()
        
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        let timeString = timeFormatter.string(from: fixtureDate)
        
        let shortStatus = r.fixture.status.short.rawValue
        
        let venueName = [r.fixture.venue.name, r.fixture.venue.city]
            .compactMap { $0 }
            .joined(separator: ", ")
        
        let winnerTeam = r.teams.home.winner == true
        ? r.teams.home.name
        : (r.teams.away.winner == true ? r.teams.away.name : nil)
        
        return Match(
            id: r.fixture.id,
            status: shortStatus,
            date: fixtureDate,
            dateHours: timeString,
            league: r.league.name,
            leagueLogo: r.league.logo,
            leagueCountry: r.league.country,
            leagueCountryFlag: r.league.flag,
            homeTeam: r.teams.home.name,
            awayTeam: r.teams.away.name,
            homeTeamLogo: r.teams.home.logo,
            awayTeamLogo: r.teams.away.logo,
            winner: winnerTeam,
            homeScore: r.goals.home,
            awayScore: r.goals.away,
            time: r.fixture.status.elapsed,
            extraTime: r.fixture.status.extra,
            referee: r.fixture.referee,
            venue: venueName,
            events: []
        )
    }
    
    private func createNotificationBody(for match: Match, teamName: String) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        
        let matchTime = formatter.string(from: match.date)
        let opponent = match.homeTeam == teamName ? match.awayTeam : match.homeTeam
        let venue = match.homeTeam == teamName ?
        NSLocalizedString("at home", comment: "Playing at home") :
        NSLocalizedString("away", comment: "Playing away")
        
        return String(format: NSLocalizedString("%@ vs %@ - %@ %@", comment: "Match notification body"),
                      match.homeTeam, match.awayTeam, venue, matchTime)
    }
    
    func refreshNotifications(context: ModelContext) async {
        await scheduleNotificationsForFavoriteTeams(context: context)
    }
    
    func clearAllNotifications() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }
    
    func getPendingNotificationsCount() async -> Int {
        let requests = await center.pendingNotificationRequests()
        return requests.count
    }
}

struct NotificationSettingsView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var notificationContext: NotificationContext
    @State private var pendingCount = 0
    @State private var isRefreshing = false
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack {
                        Image(systemName: "bell.fill")
                            .foregroundColor(.blue)
                        VStack(alignment: .leading) {
                            Text("Match Notifications")
                                .font(.headline)
                            Text("Get notified 1 hour before your favorite teams play")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        
                        if notificationContext.isAuthorized {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        } else {
                            Button("Enable") {
                                Task {
                                    await notificationContext.requestNotificationPermission()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                } header: {
                    Text("Permissions")
                }
                
                if notificationContext.isAuthorized {
                    Section {
                        HStack {
                            Text("Pending Notifications")
                            Spacer()
                            Text("\(pendingCount)")
                                .foregroundColor(.secondary)
                        }
                        
                        Button {
                            Task {
                                isRefreshing = true
                                await notificationContext.refreshNotifications(context: context)
                                pendingCount = await notificationContext.getPendingNotificationsCount()
                                isRefreshing = false
                            }
                        } label: {
                            HStack {
                                if isRefreshing {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "arrow.clockwise")
                                }
                                Text("Refresh Notifications")
                            }
                        }
                        .disabled(isRefreshing)
                        
                        Button("Clear All Notifications") {
                            notificationContext.clearAllNotifications()
                            pendingCount = 0
                        }
                        .foregroundColor(.red)
                    } header: {
                        Text("Manage")
                    }
                }
            }
            .navigationTitle("Notifications")
            .task {
                pendingCount = await notificationContext.getPendingNotificationsCount()
            }
        }
    }
}

extension App {
    func setupNotifications() {
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }
}

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    
    private override init() {}
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        
        if let teamId = userInfo["teamId"] as? Int {
            NotificationCenter.default.post(name: .navigateToTeam, object: teamId)
        }
        
        completionHandler()
    }
}

extension Notification.Name {
    static let navigateToTeam = Notification.Name("navigateToTeam")
}
