import Foundation

protocol Endpointable {
    var path: String { get }
    var scheme: String { get }
    var method: HTTPMethod { get }
    var host: String { get }
    var port: Int? { get }
    var parameters: [URLQueryItem]? { get }
    var url: URL? { get }
    var headers: [String: String] { get }
}

extension Endpointable {
    var scheme : String { "https" }
    var host : String { "v3.football.api-sports.io" }
    var port : Int? { nil }
    var method : HTTPMethod { .get }
    var url: URL? {
        var components = URLComponents()
        components.scheme = scheme
        components.host = host
        components.path = path
        components.port = port
        components.queryItems = parameters
        
        return components.url
    }
    var headers: [String: String] {
        [
            "x-apisports-key": "02d8129608028c56f61744ee4748a318",
        ]
    }
}
