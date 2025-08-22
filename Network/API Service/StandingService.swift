import Foundation

protocol StandingsServiceFetchable {
    func fetchStandings(for leagueId: Int, season: Int) async throws -> [StandingsAPIModel.Response]
}

struct StandingsService {
    let client: APIClientFetchable
}

extension StandingsService: StandingsServiceFetchable {
    func fetchStandings(for leagueId: Int, season: Int = 2024) async throws -> [StandingsAPIModel.Response] {
        let data = try await client.fetch(endpoint: StandingsEndpoint.standings(leagueId: leagueId, season: season))
        let response = try model(from: data, as: StandingsAPIModel.self)
        return response.response
    }
}

extension StandingsService: ModelDecodable {}
