import Foundation

protocol SearchServiceFetchable {
    func searchTeams(named name: String) async throws -> [SearchAPIModel.Response]
    func fetchTeam(id: Int) async throws -> TeamAPIModel.Response
}

struct SearchService {
    let client: APIClientFetchable
}

extension SearchService: SearchServiceFetchable {
    func searchTeams(named name: String) async throws -> [SearchAPIModel.Response] {
        let data = try await client.fetch(endpoint: SearchEndpoint.searchTeams(name: name))
        let apiResponse = try model(from: data, as: SearchAPIModel.self)
        return apiResponse.response
    }

    func fetchTeam(id: Int) async throws -> TeamAPIModel.Response {
        let data = try await client.fetch(endpoint: SearchEndpoint.team(id: id))
        let apiResponse = try model(from: data, as: TeamAPIModel.self)
        guard let response = apiResponse.response.first else {
            throw URLError(.badServerResponse)
        }
        return response
    }
}

extension SearchService: ModelDecodable {}
