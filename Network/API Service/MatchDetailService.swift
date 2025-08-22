import Foundation

protocol MatchDetailServiceFetchable {
    func fetchMatchDetailData(for id: Int) async throws -> [MatchDetailAPIModel.Response]
}

struct MatchDetailService {
    let client: APIClientFetchable
}

extension MatchDetailService: MatchDetailServiceFetchable, ModelDecodable {
    func fetchMatchDetailData(for id: Int) async throws -> [MatchDetailAPIModel.Response] {
        let data = try await client.fetch(endpoint: FixturesEndpoint.matchDetails(id: id))
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let apiModel = try decoder.decode(MatchDetailAPIModel.self, from: data)
        
        return apiModel.response
    }
}
