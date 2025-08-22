//
//  TeamVenueView.swift
//  ScoreSync
//
//  Created by Arruda, Francisco on 27/06/2025.
//

import Foundation
import SwiftUI

struct TeamVenueView: View {
    let name: String?
    let city: String?
    let capacity: Int?
    let surface: String?
    let imageUrl: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Venue")
                .font(.title2)
                .bold()
            TeamVenuePlaceholder(imageUrl: imageUrl)
            if let name = name {
                Text(name).font(.headline)
            }
            if let city = city {
                Text("Location: \(city)")
            }
            if let capacity = capacity {
                Text("Capacity: \(capacity.formatted(.number.grouping(.never)))")
            }
            if let surface = surface {
                Text("Surface: \(surface)")
            }
        }
    }
}
