import Foundation

enum FixturesEndpoint: Endpointable {
    case fixtures(date: String)
    case matchDetails(id: Int)
    case liveAll          
    case teamLast(team: Int, count: Int)
    case teamNext(team: Int, count: Int)
    
    var path: String { "/fixtures" }
    
    var parameters: [URLQueryItem]? {
        switch self {
        case .fixtures(let date):
            return [ URLQueryItem(name: "date", value: date) ]
        case .matchDetails(let id):
            return [ URLQueryItem(name: "id",   value: String(id)) ]
        case .liveAll:
            return [ URLQueryItem(name: "live", value: "all") ]
        case .teamLast(let team, let count):
            return [
                URLQueryItem(name: "team", value: String(team)),
                URLQueryItem(name: "last", value: String(count))
            ]
        case .teamNext(let team, let count):
            return [
                URLQueryItem(name: "team", value: String(team)),
                URLQueryItem(name: "next", value: String(count))
            ]
        }
    }
}
