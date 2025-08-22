//
//  TeamDetailsView.swift
//  ScoreSync
//
//  Created by Arruda, Francisco on 27/06/2025.
//

import Foundation
import SwiftUI

struct TeamDetailsView: View {
    let country: String?
    let founded: Int?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let country = country {
                Text("Country: \(country)")
            }
            if let founded = founded {
                Text("Founded: \(founded.formatted(.number.grouping(.never)))")
            }
        }
    }
}
