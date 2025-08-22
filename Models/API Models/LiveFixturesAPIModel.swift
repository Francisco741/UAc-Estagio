import Foundation

// MARK: - FixturesAPIModel
struct LiveFixturesAPIModel: Decodable {
    let get: String
    let parameters: MatchesParameters
    let errors: [String]
    let results: Int
    let paging: PagingAPIModel
    let response: [Response]
    
    // MARK: - MatchesParameters
    struct MatchesParameters: Decodable {
        let live: String
    }
    
    // MARK: - Response
    struct Response: Decodable {
        let fixture: Fixture
        let league: League
        let teams: Teams
        let goals: Goals
        let score: Score
        
        // MARK: - Fixture
        struct Fixture: Decodable, Identifiable {
            let id: Int
            let referee: String?
            let timezone: String?
            let date: String?
            let timestamp: Int?
            let periods: Periods
            let venue: Venue
            let status: Status

            // MARK: - Periods
            struct Periods: Decodable {
                let first: Int?
                let second: Int?
            }
            
            // MARK: - Venue
            struct Venue: Decodable {
                let id: Int?
                let name: String?
                let city: String?
            }
            
            // MARK: - Status
            struct Status: Decodable {
                let long: Long
                let short: Short
                let elapsed: Int?
                let extra: Int?
                
                // MARK: - Long
                enum Long: String, Decodable {
                    case tbd            = "Time to be defined"
                    case notStarted     = "Not Started"
                    case firstHalf      = "First Half"
                    case halftime       = "Halftime"
                    case secondHalf     = "Second Half"
                    case extraTime      = "Extra Time"
                    case breakTime      = "Break Time"
                    case penaltyInProgress  = "Penalty in progress"
                    case matchSuspended     = "Match Suspended"
                    case matchInterrupted   = "Match Interrupted"
                    case matchFinished      = "Match Finished"
                    case matchPostponed     = "Match Postponed"
                    case matchCancelled     = "Match Cancelled"
                    case matchAbandoned     = "Match Abandoned"
                    case technicalLoss      = "Technical loss"
                    case walkOver           = "WalkOver"
                    case inProgress         = "In Progress"
                }
                
                // MARK: - Short
                enum Short: String, Decodable {
                    case tbd        = "TBD"
                    case notStarted = "NS"
                    case firstHalf  = "1H"
                    case halftime   = "HT"
                    case secondHalf = "2H"
                    case extraTime  = "ET"
                    case breakTime  = "BT"
                    case penaltyInProgress = "P"
                    case matchSuspended    = "SUSP"
                    case matchInterrupted  = "INT"
                    case matchFinished     = "FT"
                    case afterExtraTime    = "AET"
                    case penaltyShootout   = "PEN"
                    case matchPostponed    = "PST"
                    case matchCancelled    = "CANC"
                    case matchAbandoned    = "ABD"
                    case technicalLoss     = "AWD"
                    case walkOver          = "WO"
                    case inProgress        = "LIVE"
                }
            }
        }
        
        // MARK: - League
        struct League: Decodable {
            let id: Int
            let name: String
            let country: String
            let logo: String?
            let flag: String?
            let season: Int
            let round: String?
            let standings: Bool
        }
        
        // MARK: - Teams
        struct Teams: Decodable {
            let home: Team
            let away: Team
            
            // MARK: - Team
            struct Team: Decodable {
                let id: Int
                let name: String
                let logo: String?
                let winner: Bool?
            }
        }
        
        // MARK: - Goals
        struct Goals: Decodable {
            let home: Int?
            let away: Int?
        }
        
        // MARK: - Score
        struct Score: Decodable {
            let halftime: Goals
            let fulltime: Goals
            let extratime: Goals
            let penalty: Goals
        }
    }
}
