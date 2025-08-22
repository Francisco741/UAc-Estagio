import Foundation

// MARK: - TeamAPIModel
struct TeamAPIModel: Decodable {
    let get: String
    let parameters: ParametersAPIModel
    let errors: [String]
    let results: Int
    let paging: PagingAPIModel
    let response: [Response]
    
    // MARK: - Response
    struct Response: Decodable {
        let team: Team
        let venue: Venue
        
        // MARK: - Team
        struct Team: Decodable, Identifiable {
            let id: Int
            let name: String
            let code: String?
            let country: String?
            let founded: Int?
            let national: Bool
            let logo: String?
        }
        
        // MARK: - Venue
        struct Venue: Decodable {
            let id: Int?
            let name: String?
            let address: String?
            let city: String?
            let capacity: Int?
            let surface: String?
            let image: String?
        }
    }
}
