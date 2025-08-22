//
//  MatchDetailModel.swift
//  ScoreSync
//
//  Created by Arruda, Francisco on 20/06/2025.
//

import Foundation

struct MatchEvent: Identifiable {
    let id = UUID()
    let time: Int
    let extra: Int?
    let eventType: String
    let playerName: String
    let playerPosition: String?
    let playerNumber: Int?
    let playerPhoto: String?
    let teamLogo: String?
    let assistName: String?
    let assistPhoto: String?
    
    var isGoal: Bool { eventType == "Goal" }
    var isCard: Bool { eventType == "Card" }
    var isSubst: Bool { eventType == "subst" }
    var isVar: Bool { eventType == "Var" }
}
