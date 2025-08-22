import Foundation

@MainActor
class TeamViewModel: ObservableObject {
    @Published var lastMatches: [Match] = []
    @Published var nextMatches: [Match] = []
    @Published var isLoadingLast = false
    @Published var isLoadingNext = false
    @Published var errorLast: String?
    @Published var errorNext: String?
    
    private let service: TeamMatchesServiceFetchable
    
    init(service: TeamMatchesServiceFetchable = TeamMatchesService(client: APIClient(session: .init(configuration: .default)))) {
        self.service = service
    }
    
    func loadLast(teamId: Int, count: Int = 5) async {
        isLoadingLast = true; errorLast = nil
        defer { isLoadingLast = false }
        do {
            let resp = try await service.fetchLastFixtures(team: teamId, count: count)
            lastMatches = resp.map(parse(_:))
        } catch {
            errorLast = error.localizedDescription
            lastMatches = []
        }
    }
    
    func loadNext(teamId: Int, count: Int = 5) async {
        isLoadingNext = true; errorNext = nil
        defer { isLoadingNext = false }
        do {
            let resp = try await service.fetchNextFixtures(team: teamId, count: count)
            nextMatches = resp.map(parse(_:))
        } catch {
            errorNext = error.localizedDescription
            nextMatches = []
        }
    }
    
    private func parse(_ r: FixturesAPIModel.Response) -> Match {
        let isoFmt = DateFormatter()
        isoFmt.locale = Locale(identifier: "en_US_POSIX")
        isoFmt.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        let date = isoFmt.date(from: r.fixture.date ?? "") ?? .now
        
        let tf = DateFormatter(); tf.dateFormat = "HH:mm"
        let timeStr = tf.string(from: date)
        
        let winner = r.teams.home.winner == true
        ? r.teams.home.name
        : (r.teams.away.winner == true ? r.teams.away.name : nil)
        
        let venueName = [r.fixture.venue.name, r.fixture.venue.city]
            .compactMap { $0 }
            .joined(separator: ", ")
        
        return Match(
            id:               r.fixture.id,
            status:           r.fixture.status.short.rawValue,
            date:             date,
            dateHours:        timeStr,
            league:           r.league.name,
            leagueLogo:       r.league.logo,
            leagueCountry:    r.league.country,
            leagueCountryFlag:r.league.flag,
            homeTeam:         r.teams.home.name,
            awayTeam:         r.teams.away.name,
            homeTeamLogo:     r.teams.home.logo,
            awayTeamLogo:     r.teams.away.logo,
            winner:           winner,
            homeScore:        r.goals.home,
            awayScore:        r.goals.away,
            time:             r.fixture.status.elapsed,
            extraTime:        r.fixture.status.extra,
            referee:          r.fixture.referee,
            venue:            venueName,
            events:           []
        )
    }
}
