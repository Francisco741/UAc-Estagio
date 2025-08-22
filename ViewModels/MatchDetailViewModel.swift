import Foundation

@MainActor
class MatchDetailViewModel: ObservableObject {
    enum Tab: String, CaseIterable, Identifiable {
        case events = "Events"
        case statistics = "Statistics"
        case lineups = "Lineups"
        var id: String { rawValue }
    }
    
    @Published var selectedTab: Tab = .events
    
    @Published var events: [MatchEvent] = []
    @Published var lineups: [MatchDetailAPIModel.Response.Lineup] = []
    @Published var statistics: [MatchDetailAPIModel.Response.ResponseStatistic] = []
    
    @Published var isLoadingEvents     = false
    @Published var isLoadingLineups    = false
    @Published var isLoadingStatistics = false
    
    @Published var errorMessage: String?
    
    private let service: MatchDetailServiceFetchable
    private var rawResponses: [MatchDetailAPIModel.Response] = []
    
    init(service: MatchDetailServiceFetchable = MatchDetailService(client: APIClient(session: .init(configuration: .default)))) {
        self.service = service
    }
    
    @Published var photoMap: [Int: String?] = [:]
    
    func loadAllDetails(for fixtureId: Int) async {
        errorMessage = nil
        do {
            rawResponses = try await service.fetchMatchDetailData(for: fixtureId)
            buildPhotoMap()
            await loadEvents()
            await loadLineups()
            await loadStatistics()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func buildPhotoMap() {
        guard let resp = rawResponses.first else { return }
        var m: [Int: String?] = [:]
        for block in resp.players {
            block.players?.forEach { detail in
                if let pid = detail.player.id {
                    m[pid] = detail.player.photo
                }
            }
        }
        photoMap = m
    }
    
    func loadEvents() async {
        guard let resp = rawResponses.first else { return }
        isLoadingEvents = true
        defer { isLoadingEvents = false }
        
        var rosterMap = [Int:(pos: String?, number: Int?)]()
        resp.lineups.forEach { lineup in
            lineup.startXI?.forEach { p in
                if let pid = p.player.id {
                    rosterMap[pid] = (p.player.pos, p.player.number)
                }
            }
            lineup.substitutes?.forEach { p in
                if let pid = p.player.id {
                    rosterMap[pid] = (p.player.pos, p.player.number)
                }
            }
        }
        var statsMap = [Int:(photo: String?, pos: String?, number: Int?)]()
        resp.players.forEach { block in
            block.players?.forEach { detail in
                let p = detail.player
                if let pid = p.id {
                    statsMap[pid] = (p.photo, p.pos, p.number)
                }
            }
        }
        
        let mapped = resp.events.map { e -> MatchEvent in
            let pid       = e.player.id ?? -1
            let assistId  = e.assist.id
            let photo     = statsMap[pid]?.photo
            let pos       = statsMap[pid]?.pos   ?? rosterMap[pid]?.pos
            let number    = statsMap[pid]?.number ?? rosterMap[pid]?.number
            let assistPho = assistId.flatMap { statsMap[$0]?.photo }
            
            return MatchEvent(
                time:           e.time.elapsed,
                extra:          e.time.extra,
                eventType:      e.type.rawValue,
                playerName:     e.player.name ?? "",
                playerPosition: pos,
                playerNumber:   number,
                playerPhoto:    photo,
                teamLogo:       e.team.logo,
                assistName:     e.assist.name,
                assistPhoto:    assistPho
            )
        }
        
        let reversed = mapped.reversed()
        
        events = Array(reversed)
    }
    
    func loadLineups() async {
        guard let resp = rawResponses.first else { return }
        isLoadingLineups = true
        defer { isLoadingLineups = false }
        lineups = resp.lineups
    }
    
    
    func loadStatistics() async {
        guard let resp = rawResponses.first else { return }
        isLoadingStatistics = true
        defer { isLoadingStatistics = false }
        statistics = resp.statistics
    }
    
}
