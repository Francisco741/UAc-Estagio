import Foundation

protocol CountriesServiceFetchable {
    func fetchCountries() async throws -> [CountriesAPIModel.Country]
}

struct CountriesService {
    let client: APIClientFetchable
}

extension CountriesService: CountriesServiceFetchable {
    func fetchCountries() async throws -> [CountriesAPIModel.Country] {
        let data = try await client.fetch(endpoint: CountriesEndpoint.countries)
        let response = try model(from: data, as: CountriesAPIModel.self)
        return response.response
    }
}

extension CountriesService: ModelDecodable {}
