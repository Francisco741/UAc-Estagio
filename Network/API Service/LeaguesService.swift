import Foundation

protocol LeaguesServiceFetchable {
    func fetchLeagues(for country: String) async throws -> [LeaguesAPIModel.Response.League]
}

struct LeaguesService {
    let client: APIClientFetchable
}

extension LeaguesService: LeaguesServiceFetchable {
    func fetchLeagues(for country: String) async throws -> [LeaguesAPIModel.Response.League] {
        let data = try await client.fetch(endpoint: LeaguesEndpoint.leagues(country: country))
        let response = try model(from: data, as: LeaguesAPIModel.self)
        return response.response.map { $0.league }
    }
}

extension LeaguesService: ModelDecodable {}
