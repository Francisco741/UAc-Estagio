import Foundation

@MainActor
class MatchesViewModel: ObservableObject {
    @Published var matches: [Match] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let service: FixturesServiceFetchable
    
    init(service: FixturesServiceFetchable = FixturesService(client: APIClient(session: .init(configuration: .default)))) {
        self.service = service
    }
    
    func loadFixtures(on date: Date) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let responses = try await service.fetchFixturesData(for: date)
            
            let mapped = responses.map(parseFixtureData)
            
            self.matches = mapped
            
        } catch {
            self.errorMessage = error.localizedDescription
            self.matches = []
        }
        
        isLoading = false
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
}
