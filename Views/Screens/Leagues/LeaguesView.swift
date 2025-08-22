import SwiftUI

struct LeaguesView: View {
    let country: CountriesAPIModel.Country
    @State private var leagues: [LeaguesAPIModel.Response.League] = []
    @State private var errorMessage: String?
    @State private var isLoading = true
    
    let service = LeaguesService(client: APIClient(session: .init(configuration: .default)))
    
    var body: some View {
        ZStack {
            Color(red: 0.9, green: 0.9, blue: 0.9)
                .ignoresSafeArea()
            Group {
                if let errorMessage = errorMessage {
                    Text("Error: \(errorMessage)")
                        .foregroundColor(.red)
                } else if isLoading {
                    ProgressView("Loading leagues...")
                } else if leagues.isEmpty {
                    Text("No leagues found")
                        .foregroundColor(.secondary)
                } else {
                    // Lista com as ligas do país
                    List(leagues) { league in
                        NavigationLink(destination: LeagueDetailView(league: league)) {
                            HStack {
                                if let logo = league.logo, let url = URL(string: logo) {
                                    AsyncImage(url: url) { phase in
                                        if let image = phase.image {
                                            image
                                                .resizable()
                                                .scaledToFit()
                                        } else if phase.error != nil {
                                            Image(systemName: "trophy")
                                                .resizable()
                                                .foregroundColor(.secondary)
                                        } else {
                                            ProgressView()
                                        }
                                    }
                                    .frame(width: 40, height: 40)
                                } else {
                                    Image(systemName: "trophy")
                                        .resizable()
                                        .frame(width: 40, height: 40)
                                        .foregroundColor(.secondary)
                                }
                                
                                Text(league.name)
                                    .font(.system(size: 16))
                            }
                        }
                    }
                }
            }
            .navigationTitle(country.name)
            .task { await loadLeagues() }
        }
    }
    private func loadLeagues() async {
        do {
            leagues = try await service.fetchLeagues(for: country.name.lowercased())
            await MainActor.run {
                isLoading = false
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
}

#Preview {
    let portugal = CountriesAPIModel.Country(name: "Portugal", code: "PT", flag: "")
    LeaguesView(country: portugal)
}
