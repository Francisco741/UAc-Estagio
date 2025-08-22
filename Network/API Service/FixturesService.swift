import Foundation

protocol FixturesServiceFetchable {
    func fetchFixturesData(for date: Date) async throws -> [FixturesAPIModel.Response]
}

struct FixturesService {
    let client: APIClientFetchable
}

extension FixturesService: FixturesServiceFetchable, ModelDecodable {
    func fetchFixturesData(for date: Date) async throws -> [FixturesAPIModel.Response] {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        let dateString = df.string(from: date)

        let data = try await client.fetch(endpoint: FixturesEndpoint.fixtures(date: dateString))
        let apiModel = try model(from: data, as: FixturesAPIModel.self)
        return apiModel.response
    }
}
