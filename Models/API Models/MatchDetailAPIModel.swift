//
//  MatchAPIModel.swift
//  ScoreSync
//
//  Created by Arruda, Francisco on 04/06/2025.
//

import Foundation

// MARK: - MatchAPIModel
struct MatchDetailAPIModel: Decodable {
    let get: String
    let parameters: ParametersAPIModel
    let errors: [String]
    let results: Int
    let paging: PagingAPIModel
    let response: [Response]
    
    // MARK: - Response
    struct Response: Decodable {
        let fixture: Fixture
        let league: League
        let teams: Teams
        let goals: Goal
        let score: Score
        let events: [Event]
        let lineups: [Lineup]
        let statistics: [ResponseStatistic]
        let players: [ResponsePlayer]
        
        // MARK: - Fixture
        struct Fixture: Decodable {
            let id: Int
            let referee: String?
            let timezone: String
            let date: Date
            let timestamp: Int
            let periods: Periods
            let venue: Venue?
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
                let long: String
                let short: String
                let elapsed: Int?
                let extra: Int?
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
            let home: Response.Event.Team
            let away: Response.Event.Team
        }
        
        // MARK: - Goal
        struct Goal: Decodable {
            let home: Int?
            let away: Int?
        }
        
        // MARK: - Score
        struct Score: Decodable {
            let halftime: Goal
            let fulltime: Goal
            let extratime: Goal?
            let penalty: Goal?
        }
        
        // MARK: - Event
        struct Event: Decodable, Identifiable {
            let time: Time
            let team: Team
            let player: Player
            let assist: Assist
            let type: TypeEnum
            let detail: String
            let comments: String?
            
            var id = UUID()
            
            private enum CodingKeys: String, CodingKey {
                case time, team, player, assist, type, detail, comments
            }
            
            // MARK: - Time
            struct Time: Decodable {
                let elapsed: Int
                let extra: Int?
            }
            
            // MARK: - Team
            struct Team: Decodable {
                let id: Int
                let name: String
                let logo: String?
                let winner: Bool?
                let colors: Colors?
                let update: String?
                
                // MARK: - Colors
                struct Colors: Decodable {
                    let player: PlayerColors
                    let goalkeeper: GoalkeeperColors
                    
                    // MARK: - PlayerColors
                    struct PlayerColors: Codable {
                        let primary: String?
                        let number: String?
                        let border: String?
                    }
                    
                    // MARK: - GoalkeeperColors
                    struct GoalkeeperColors: Codable {
                        let primary: String?
                        let number: String?
                        let border: String?
                    }
                }
                
            }
            
            // MARK: - Player
            struct Player: Decodable {
                let id: Int?
                let name: String?
                let photo: String?
                let number: Int?
                let pos: String?
                let grid : String?
            }
            
            // MARK: - Assist
            struct Assist: Decodable {
                let id: Int?
                let name: String?
            }
            
            // MARK: - TypeEnum
            enum TypeEnum: String, Decodable {
                case card = "Card"
                case goal = "Goal"
                case subst = "subst"
                case varef = "Var"
            }
        }
        
        // MARK: - Lineup
        struct Lineup: Decodable {
            let team: Response.Event.Team
            let formation: String?
            let startXI: [PlayerEntry]?
            let substitutes: [PlayerEntry]?
            let coach: Coach?
            
            // MARK: - PlayerEntry
            struct PlayerEntry: Decodable {
              let player: Event.Player
            }
            
            // MARK: - Coach
            struct Coach: Decodable {
                let id: Int?
                let name: String?
                let photo: String?
            }
        }
        
        // MARK: - ResponseStatistic
        struct ResponseStatistic: Decodable {
            let team: Response.Event.Team
            let statistics: [TeamStatistic]?
            
            // MARK: - TeamStatistic
            struct TeamStatistic: Decodable {
                let type: String
                let value: String?
                
                private enum CodingKeys: String, CodingKey {
                    case type, value
                }
                
                init(from decoder: Decoder) throws {
                    let c = try decoder.container(keyedBy: CodingKeys.self)
                    self.type = try c.decode(String.self, forKey: .type)
                    if let s = try? c.decode(String.self, forKey: .value) {
                        self.value = s
                    }
                    else if let i = try? c.decode(Int.self, forKey: .value) {
                        self.value = String(i)
                    }
                    else {
                        self.value = nil
                    }
                }
            }
        }
        
        // MARK: - ResponsePlayer
        struct ResponsePlayer: Decodable {
            let team: Response.Event.Team
            let players: [PlayerDetails]?
            
            // MARK: - PlayerPlayer
            struct PlayerDetails: Decodable {
                let player: Response.Event.Player
                let statistics: [PlayerStatistic]
                
                // MARK: - PlayerStatistic
                struct PlayerStatistic: Decodable {
                    let games: Games
                    let offsides: Int?
                    let shots: Shots
                    let goals: PlayerGoals
                    let passes: Passes
                    let tackles: Tackles
                    let duels: Duels
                    let dribbles: Dribbles
                    let fouls: Fouls
                    let cards: Cards
                    let penalty: Penalty
                    
                    // MARK: - Games
                    struct Games: Decodable {
                        let minutes: Int?
                        let number: Int?
                        let position: String?
                        let rating: String?
                        let captain: Bool?
                        let substitute: Bool?
                    }
                    
                    // MARK: - Shots
                    struct Shots: Decodable {
                        let total: Int?
                        let on: Int?
                    }
                    
                    // MARK: - StatisticGoals
                    struct PlayerGoals: Decodable {
                        let total: Int?
                        let conceded: Int?
                        let assists: Int?
                        let saves: Int?
                    }
                    
                    // MARK: - Passes
                    struct Passes: Decodable {
                        let total: Int?
                        let key: Int?
                        let accuracy: String?
                    }
                    
                    // MARK: - Tackles
                    struct Tackles: Decodable {
                        let total: Int?
                        let blocks: Int?
                        let interceptions: Int?
                    }
                    
                    // MARK: - Duels
                    struct Duels: Decodable {
                        let total: Int?
                        let won: Int?
                    }
                    
                    // MARK: - Dribbles
                    struct Dribbles: Decodable {
                        let attempts: Int?
                        let success: Int?
                        let past: Int?
                    }
                    
                    // MARK: - Fouls
                    struct Fouls: Decodable {
                        let drawn: Int?
                        let committed: Int?
                    }
                    
                    // MARK: - Cards
                    struct Cards: Decodable {
                        let yellow: Int?
                        let red: Int?
                    }
                    // MARK: - Penalty
                    struct Penalty: Decodable {
                        let won: Int?
                        let commited: Int?
                        let scored: Int?
                        let missed: Int?
                        let saved: Int?
                    }
                    
                }
            }
        }
    }
}
