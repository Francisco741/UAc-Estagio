// LiveMatchesService.swift

import Foundation

protocol LiveMatchesServiceFetchable {
    func fetchLiveFixtures() async throws -> [LiveFixturesAPIModel.Response]
}

struct LiveMatchesService {
    let client: APIClientFetchable
}

extension LiveMatchesService: LiveMatchesServiceFetchable, ModelDecodable {
    func fetchLiveFixtures() async throws -> [LiveFixturesAPIModel.Response] {
        let data     = try await client.fetch(endpoint: FixturesEndpoint.liveAll)
        let apiModel = try model(from: data, as: LiveFixturesAPIModel.self)
        return apiModel.response
    }
}
