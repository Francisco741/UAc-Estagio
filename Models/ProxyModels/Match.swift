import Foundation

struct Match: Identifiable {
    let id: Int
    let status: String
    let date: Date
    let dateHours: String?
    let league: String
    let leagueLogo: String?
    let leagueCountry: String
    let leagueCountryFlag: String?
    let homeTeam: String
    let awayTeam: String
    let homeTeamLogo: String?
    let awayTeamLogo: String?
    let winner: String?
    let homeScore: Int?
    let awayScore: Int?
    let time: Int?
    let extraTime: Int?
    let referee: String?
    let venue: String?
    let events: [MatchEvent]
    
    var isLive: Bool { return ["1H", "2H", "HT", "ET", "P", "BT", "SUSP", "INT", "LIVE"].contains(status) }
    var isInPlay: Bool { return ["1H", "2H", "ET"].contains(status) }
    var isUpcoming: Bool { return ["NS", "TBD"].contains(status) }
    var isFinished: Bool { return ["FT", "AET", "PEN", "CANC", "ABD", "AWD", "WO"].contains(status) }
}
