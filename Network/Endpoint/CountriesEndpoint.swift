import Foundation

// primeiro endpoint
enum CountriesEndpoint: Endpointable {
    case countries
    
    // var scheme: String { "https" }
    // var host: String { "localhost" }
    // var port: Int? { 8003 }
    
    var path: String {
        switch self {
            // case let .fixtures(date):
        case .countries:
            return "/countries"
        }
    }
    
    var parameters: [URLQueryItem]? {
        nil
    }
}
