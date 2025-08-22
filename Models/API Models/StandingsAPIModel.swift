import Foundation

// MARK: - StandingsAPIModel
struct StandingsAPIModel: Decodable {
    let get: String
    let parameters: StandingsParameters
    let errors: [String]
    let results: Int
    let paging: PagingAPIModel
    let response: [Response]
    
    // MARK: - StandingsParameters
    struct StandingsParameters: Decodable {
        let league: String
        let season: String
    }
    
    // MARK: - Response
    struct Response: Decodable {
        let league: League
        
        // MARK: - League
        struct League: Decodable {
            let id: Int
            let name: String
            let country: String
            let logo: String?
            let flag: String
            let season: Int
            let standings: [[TeamStanding]]
            
            // MARK: - TeamStanding
            struct TeamStanding: Decodable, Identifiable {
                let rank: Int
                let team: Team
                let points: Int
                let goalsDiff: Int
                let group: String
                let form: String
                let status: String
                let description: String?
                let all: MatchStats?
                let home: MatchStats?
                let away: MatchStats?
                let update: String?
                
                var id: Int { team.id }
                
                // MARK: - Team
                struct Team: Decodable {
                    let id: Int
                    let name: String
                    let logo: String?
                }
                
                // MARK: - MatchStats
                struct MatchStats: Decodable {
                    let played: Int
                    let win: Int
                    let draw: Int
                    let lose: Int
                    let goals: Goals?
                    
                    // MARK: - Goals
                    struct Goals: Decodable {
                        let `for`: Int
                        let against: Int
                    }
                }
                
            }
            
        }
    }
}
