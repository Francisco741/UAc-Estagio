import Foundation

// MARK: - LeaguesAPIModel
struct LeaguesAPIModel: Decodable {
    let get: String
    let parameters: LeaguesParameters
    let errors: [String]
    let results: Int
    let paging: PagingAPIModel
    let response: [Response]
    
    // MARK: - LeaguesParameters
    struct LeaguesParameters: Decodable {
        let country: String
    }
    
    // MARK: - Response
    struct Response: Decodable {
        let league: League
        let country: Country
        let seasons: [Season]
        
        // MARK: - League
        struct League: Decodable, Identifiable {
            let id: Int
            let name: String
            let type: LeagueTypeEnum
            let logo: String?
            
            var leagueId: Int { id }
            
            // MARK: - LeagueTypeEnum
            enum LeagueTypeEnum: String, Decodable {
                case cup = "Cup"
                case league = "League"
            }
            
        }
        
        // MARK: - Country
        struct Country: Decodable {
            let name: String
            let code: String?
            let flag: String?
        }
        
        // MARK: - Season
        struct Season: Decodable {
            let year: Int
            let start: String?
            let end: String?
            let current: Bool
            let coverage: Coverage
            
            // MARK: - Coverage
            struct Coverage: Decodable {
                let fixtures: Fixture
                let standings: Bool
                let players: Bool
                let top_scorers: Bool
                let top_assists: Bool
                let top_cards: Bool
                let injuries: Bool
                let predictions: Bool
                let odds: Bool
                
                // MARK: - Fixture
                struct Fixture: Decodable {
                    let events: Bool
                    let lineups: Bool
                    let statistics_fixtures: Bool
                    let statistics_players: Bool
                }
            }
        }
    }
}
