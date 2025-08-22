import Foundation

@MainActor
class LiveMatchesViewModel: ObservableObject {
    @Published var liveMatches: [Match] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let service: LiveMatchesServiceFetchable
    
    init(service: LiveMatchesServiceFetchable = LiveMatchesService(client: APIClient(session: .init(configuration: .default)))) {
        self.service = service
    }
    
    func loadLiveMatches() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let responses = try await service.fetchLiveFixtures()
            self.liveMatches = responses.map(parseFixtureData)
        } catch {
            self.errorMessage = error.localizedDescription
            self.liveMatches = []
        }
        
        isLoading = false
    }
    
    private func parseFixtureData(_ r: LiveFixturesAPIModel.Response) -> Match {
        let isoFmt = DateFormatter()
        isoFmt.locale = Locale(identifier: "en_US_POSIX")
        isoFmt.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        let fixtureDate = isoFmt.date(from: r.fixture.date ?? "") ?? Date()
        
        let timeFmt = DateFormatter()
        timeFmt.dateFormat = "HH:mm"
        let timeString = timeFmt.string(from: fixtureDate)
        
        let shortStatus = r.fixture.status.short.rawValue
        
        let venueName = [r.fixture.venue.name, r.fixture.venue.city]
            .compactMap { $0 }.joined(separator: ", ")
        
        let winnerTeam = (r.teams.home.winner == true) ? r.teams.home.name
        : (r.teams.away.winner == true ? r.teams.away.name : nil)
        
        return Match(
            id:            r.fixture.id,
            status:        shortStatus,
            date:          fixtureDate,
            dateHours:     timeString,
            league:        r.league.name,
            leagueLogo:    r.league.logo,
            leagueCountry: r.league.country,
            leagueCountryFlag: r.league.flag,
            homeTeam:      r.teams.home.name,
            awayTeam:      r.teams.away.name,
            homeTeamLogo:  r.teams.home.logo,
            awayTeamLogo:  r.teams.away.logo,
            winner:        winnerTeam,
            homeScore:     r.goals.home,
            awayScore:     r.goals.away,
            time:          r.fixture.status.elapsed,
            extraTime:     r.fixture.status.extra,
            referee:       r.fixture.referee,
            venue:         venueName,
            events:        []
        )
    }
}
