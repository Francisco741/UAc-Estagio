import Foundation

enum StandingsEndpoint: Endpointable {
    case standings(leagueId: Int, season: Int)
    
    var path: String {
        return "/standings"
    }
    
    var parameters: [URLQueryItem]? {
        switch self {
        case .standings(let leagueId, let season):
            return [
                URLQueryItem(name: "league", value: "\(leagueId)"),
                URLQueryItem(name: "season", value: "\(season)")
            ]
        }
    }
}
