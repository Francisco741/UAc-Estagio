import Foundation

enum SearchEndpoint: Endpointable {
    case searchTeams(name: String)
    case team(id: Int)

    var path: String { "/teams" }
    var parameters: [URLQueryItem]? {
        switch self {
        case .searchTeams(let name):
            return [URLQueryItem(name: "search", value: name)]
        case .team(let id):
            return [URLQueryItem(name: "id", value: String(id))]
        }
    }
}
