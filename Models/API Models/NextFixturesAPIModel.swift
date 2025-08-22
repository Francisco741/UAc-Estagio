import Foundation

// MARK: - FixturesAPIModel
struct NextFixturesAPIModel: Decodable {
    let get: String
    let parameters: MatchesParameters
    let errors: [String]
    let results: Int
    let paging: PagingAPIModel
    let response: [FixturesAPIModel.Response]
    
    // MARK: - MatchesParameters
    struct MatchesParameters: Decodable {
        let next: String
        let team: String
    }
}
