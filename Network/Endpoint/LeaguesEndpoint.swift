import Foundation

enum LeaguesEndpoint: Endpointable {
    case leagues(country: String)
    
    var path: String {
        switch self {
        case .leagues:
            return "/leagues"
        }
    }
    
    var parameters: [URLQueryItem]? {
        switch self {
        case .leagues(let country):
            return [URLQueryItem(name: "country", value: country)]
        }
    }
}
