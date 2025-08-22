import Foundation

protocol TeamMatchesServiceFetchable {
    func fetchLastFixtures(team: Int, count: Int) async throws -> [FixturesAPIModel.Response]
    func fetchNextFixtures(team: Int, count: Int) async throws -> [FixturesAPIModel.Response]
}

struct TeamMatchesService {
    let client: APIClientFetchable
}

extension TeamMatchesService: TeamMatchesServiceFetchable, ModelDecodable {
    func fetchLastFixtures(team: Int, count: Int) async throws -> [FixturesAPIModel.Response] {
        let data       = try await client.fetch(endpoint: FixturesEndpoint.teamLast(team: team, count: count))
        let apiModel   = try model(from: data, as: LastFixturesAPIModel.self)
        return apiModel.response
    }
    
    func fetchNextFixtures(team: Int, count: Int) async throws -> [FixturesAPIModel.Response] {
        let data       = try await client.fetch(endpoint: FixturesEndpoint.teamNext(team: team, count: count))
        let apiModel   = try model(from: data, as: NextFixturesAPIModel.self)
        return apiModel.response
    }
}
