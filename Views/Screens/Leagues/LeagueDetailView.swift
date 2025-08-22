import SwiftUI

struct LeagueDetailView: View {
    let league: LeaguesAPIModel.Response.League
    @State private var standingsGroups: [String: [StandingsAPIModel.Response.League.TeamStanding]] = [:]
    @State private var errorMessage: String?
    @State private var isLoading = true
    
    let service = StandingsService(client: APIClient(session: .init(configuration: .default)))
    
    var body: some View {
        ZStack {
            Color(red: 0.9, green: 0.9, blue: 0.9)
                .ignoresSafeArea()
            VStack {
                // Header com o logo da liga e o seu nome
                HStack(spacing: 16) {
                    if let logoUrl = URL(string: league.logo ?? "") {
                        AsyncImage(url: logoUrl) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFit()
                            case .failure:
                                Image(systemName: "trophy")
                                    .resizable()
                                    .foregroundColor(.secondary)
                            default:
                                ProgressView()
                            }
                        }
                        .frame(width: 60, height: 60)
                    } else {
                        Image(systemName: "trophy")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.secondary)
                    }
                    
                    Text(league.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Spacer()
                }
                .padding()
                
                if isLoading {
                    ProgressView("Loading standings...")
                        .padding()
                } else if let errorMessage = errorMessage {
                    Text("Error: \(errorMessage)")
                        .foregroundColor(.red)
                        .padding()
                } else if standingsGroups.isEmpty {
                    Text("No standings available")
                        .foregroundColor(.secondary)
                        .padding()
                } else {
                    standingsContent
                }
                
                Spacer()
            }
            .task { await loadStandings() }
        }
    }
    private var standingsContent: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                ForEach(Array(standingsGroups.keys.sorted()), id: \.self) { groupName in
                    if let standings = standingsGroups[groupName] {
                        standingsTable(for: standings, groupName: groupName)
                    }
                }
            }
            .padding()
        }
    }
    
    // Tabela de classificação
    private func standingsTable(for standings: [StandingsAPIModel.Response.League.TeamStanding], groupName: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if !groupName.isEmpty && groupName != "Regular Season" {
                Text(groupName)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .padding(.bottom, 8)
            }
            
            HStack {
                Text("#")
                    .frame(width: 30)
                Text("Team")
                    .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                Text("MP")
                    .frame(width: 40)
                Text("GD")
                    .frame(width: 40)
                Text("PTS")
                    .frame(width: 40)
            }
            .font(.headline)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            
            // Filas com as equipas
            VStack(spacing: 1) {
                ForEach(standings) { standing in
                    HStack {
                        Text("\(standing.rank)")
                            .frame(width: 30)
                        
                        HStack {
                            if let logoUrl = URL(string: standing.team.logo ?? "") {
                                AsyncImage(url: logoUrl) { phase in
                                    if let image = phase.image {
                                        image
                                            .resizable()
                                            .scaledToFit()
                                    } else if phase.error != nil {
                                        Image(systemName: "soccerball")
                                            .foregroundColor(.secondary)
                                    } else {
                                        ProgressView()
                                    }
                                }
                                .frame(width: 30, height: 30)
                            } else {
                                Image(systemName: "soccerball")
                                    .frame(width: 30, height: 30)
                                    .foregroundColor(.secondary)
                            }
                            
                            Text(standing.team.name)
                                .lineLimit(1)
                        }
                        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                        
                        Text("\(standing.all?.played ?? 0)")
                            .frame(width: 40)
                        
                        Text("\(standing.goalsDiff)")
                            .frame(width: 40)
                        
                        Text("\(standing.points)")
                            .frame(width: 40)
                            .fontWeight(.bold)
                    }
                    .font(.subheadline)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color(.systemBackground))
                }
            }
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
    }
    
    private func loadStandings() async {
        do {
            let responses = try await service.fetchStandings(for: league.id)
            
            var groupedStandings: [String: [StandingsAPIModel.Response.League.TeamStanding]] = [:]
            
            for response in responses {
                for standingsArray in response.league.standings {
                    for standing in standingsArray {
                        let groupName = standing.group.isEmpty ? "Regular Season" : standing.group
                        
                        if groupedStandings[groupName] == nil {
                            groupedStandings[groupName] = []
                        }
                        groupedStandings[groupName]?.append(standing)
                    }
                }
            }
            
            for (groupName, standings) in groupedStandings {
                groupedStandings[groupName] = standings.sorted { $0.rank < $1.rank }
            }
            
            await MainActor.run {
                self.standingsGroups = groupedStandings
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
}

#Preview {
    let primeiraLiga = LeaguesAPIModel.Response.League(
        id: 94,
        name: "Primeira Liga",
        type: .league,
        logo: "https://media.api-sports.io/football/leagues/94.png"
    )
    LeagueDetailView(league: primeiraLiga)
}
