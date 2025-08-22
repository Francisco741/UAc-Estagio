import SwiftUI
import SwiftData

struct TeamView: View {
    let teamId: Int?
    let favorite: FavoriteTeam?
    
    init(teamId: Int? = nil, favorite: FavoriteTeam? = nil) {
        self.teamId = teamId
        self.favorite = favorite
        self._isFavoriteState = State(initialValue: favorite != nil)
    }
    
    @Environment(\.modelContext) private var context: ModelContext
    @EnvironmentObject private var notificationContext: NotificationContext
    @State private var teamResponse: TeamAPIModel.Response?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var isFavoriteState: Bool
    
    @StateObject private var vm = TeamViewModel()
    
    enum Tab: String, CaseIterable, Identifiable {
        case info
        case last
        case next
        
        var id: String { rawValue }
        
        var localizedTitle: String {
            switch self {
            case .info:
                return NSLocalizedString("Information", comment: "Team information tab")
            case .last:
                return NSLocalizedString("Last Matches", comment: "Team last matches tab")
            case .next:
                return NSLocalizedString("Next Matches", comment: "Team next matches tab")
            }
        }
    }
    @State private var selectedTab: Tab = .info
    
    private var currentFavorite: FavoriteTeam? {
        guard let id = teamId ?? favorite?.id else { return nil }
        let descriptor = FetchDescriptor<FavoriteTeam>(predicate: #Predicate { $0.id == id })
        return try? context.fetch(descriptor).first
    }
    
    private let service = SearchService(client: APIClient(session: .shared))
    
    var body: some View {
        VStack(spacing: 0) {
            teamHeaderView
            
            Picker("", selection: $selectedTab) {
                ForEach(Tab.allCases) { tab in
                    Text(tab.localizedTitle).tag(tab)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal)
            .background(Color.white)
            
            Divider()
            
            ZStack {
                Color(red: 0.9, green: 0.9, blue: 0.9)
                    .ignoresSafeArea()
                
                Group {
                    if selectedTab == .info {
                        infoContent
                    } else if selectedTab == .last {
                        lastMatchesContent
                    } else {
                        nextMatchesContent
                    }
                }
            }
        }
        .toolbar {
            if let teamId = teamId ?? favorite?.id {
                Button {
                    toggleFavorite(teamId: teamId)
                } label: {
                    Image(systemName: isFavoriteState ? "star.fill" : "star")
                }
            }
        }
        .task {
            await loadTeamIfNeeded()
            if let id = teamId ?? favorite?.id {
                isFavoriteState = currentFavorite != nil
            }
            if let id = teamId ?? favorite?.id {
                await vm.loadLast(teamId: id, count: 5)
                await vm.loadNext(teamId: id, count: 5)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    @ViewBuilder
    private var teamHeaderView: some View {
        if let model = favorite ?? currentFavorite {
            TeamHeaderContent(
                name: model.name,
                logoUrl: model.logoUrl
            )
        } else if let response = teamResponse {
            TeamHeaderContent(
                name: response.team.name,
                logoUrl: response.team.logo
            )
        } else if isLoading {
            VStack(spacing: 12) {
                ProgressView()
                    .scaleEffect(0.8)
                Text("Loading team...")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .frame(height: 80)
        } else if let errorMessage = errorMessage {
            VStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle")
                    .foregroundColor(.red)
                Text("Error: \(errorMessage)")
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
            }
            .frame(height: 80)
            .padding(.horizontal)
        }
    }
    
    @ViewBuilder
    private var infoContent: some View {
        if let model = favorite ?? currentFavorite {
            TeamContentView(
                name: model.name,
                logo: model.logoUrl,
                country: model.country,
                founded: model.founded,
                venueName: model.venueName,
                venueCity: model.venueCity,
                venueCapacity: model.venueCapacity,
                venueSurface: model.venueSurface,
                venueImageUrl: model.venueImageUrl
            )
        } else if let response = teamResponse {
            TeamContentView(
                name: response.team.name,
                logo: response.team.logo,
                country: response.team.country,
                founded: response.team.founded,
                venueName: response.venue.name,
                venueCity: response.venue.city,
                venueCapacity: response.venue.capacity,
                venueSurface: response.venue.surface,
                venueImageUrl: response.venue.image
            )
        } else if isLoading {
            ProgressView("Loading team...")
        } else if let errorMessage = errorMessage {
            Text("Error: \(errorMessage)")
                .foregroundColor(.red)
        }
    }
    
    @ViewBuilder
    private var lastMatchesContent: some View {
        if vm.isLoadingLast {
            ProgressView("Loading last matches…")
        } else if let err = vm.errorLast {
            Text("Error: \(err)").foregroundColor(.red)
        } else if vm.lastMatches.isEmpty {
            Text("No recent matches").foregroundColor(.gray)
        } else {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(vm.lastMatches) { m in
                        NavigationLink(destination: MatchDetailView(match: m)) {
                            GameScoreCard(match: m)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.vertical)
            }
        }
    }
    
    @ViewBuilder
    private var nextMatchesContent: some View {
        if vm.isLoadingNext {
            ProgressView("Loading next matches…")
        } else if let err = vm.errorNext {
            Text("Error: \(err)").foregroundColor(.red)
        } else if vm.nextMatches.isEmpty {
            Text("No upcoming matches").foregroundColor(.gray)
        } else {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(vm.nextMatches) { m in
                        NavigationLink(destination: MatchDetailView(match: m)) {
                            GameScoreCard(match: m)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.vertical)
            }
        }
    }
    
    private func loadTeamIfNeeded() async {
        guard favorite == nil && teamResponse == nil,
              let id = teamId
        else { return }
        
        isLoading = true
        defer { isLoading = false }
        do {
            teamResponse = try await service.fetchTeam(id: id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func toggleFavorite(teamId: Int) {
        if isFavoriteState {
            removeFromFavorites(id: teamId)
            isFavoriteState = false
        } else if let response = teamResponse {
            addToFavorites(response)
            isFavoriteState = true
        }
    }
    
    private func addToFavorites(_ response: TeamAPIModel.Response) {
        guard !isFavoriteState else { return }
        let model = FavoriteTeam(
            id: response.team.id,
            name: response.team.name,
            logoUrl: response.team.logo,
            country: response.team.country,
            founded: response.team.founded,
            venueName: response.venue.name,
            venueCity: response.venue.city,
            venueCapacity: response.venue.capacity,
            venueSurface: response.venue.surface,
            venueImageUrl: response.venue.image
        )
        context.insert(model)
        
        Task {
            await notificationContext.scheduleNotificationsForFavoriteTeams(context: context)
        }
    }
    
    private func removeFromFavorites(id: Int) {
        let descriptor = FetchDescriptor<FavoriteTeam>(predicate: #Predicate { $0.id == id })
        if let favorite = try? context.fetch(descriptor).first {
            context.delete(favorite)
            
            Task {
                await notificationContext.scheduleNotificationsForFavoriteTeams(context: context)
            }
        }
    }
}

struct TeamHeaderContent: View {
    let name: String
    let logoUrl: String?
    
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: logoUrl ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            .frame(width: 50, height: 50)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            
            Text(name)
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.leading)
            
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(Color.white)
    }
}
