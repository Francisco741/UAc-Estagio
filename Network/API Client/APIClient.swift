import Foundation

protocol APIClientFetchable {
    func fetch(endpoint: Endpointable) async throws -> Data
}

private protocol APIClientHandable {
    func handleRequest(for response: HTTPURLResponse, with data: Data) async throws -> Data
}

final class APIClient {
    let session: URLSession
    
    init(session: URLSession) {
        self.session = session
    }
}

extension APIClient: APIClientFetchable {
    func fetch(endpoint: Endpointable) async throws -> Data {
        guard let url =  endpoint.url else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.allHTTPHeaderFields = endpoint.headers
        
        let (data, response) = try await session.data(for: request)
        
        guard let response = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        // return try await handleRequest(for: response, with: data)
        return data
    }
    
}

// ficheiro networkError com todos os erros
