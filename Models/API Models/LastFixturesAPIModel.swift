import Foundation

// MARK: - FixturesAPIModel
struct LastFixturesAPIModel: Decodable {
    let get: String
    let parameters: MatchesParameters
    let errors: [String]
    let results: Int
    let paging: PagingAPIModel
    let response: [FixturesAPIModel.Response]
    
    // MARK: - MatchesParameters
    struct MatchesParameters: Decodable {
        let last: String
        let team: String
    }
}
