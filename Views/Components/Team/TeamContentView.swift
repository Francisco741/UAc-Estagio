//
//  TeamContentView.swift
//  ScoreSync
//
//  Created by Arruda, Francisco on 27/06/2025.
//

import Foundation
import SwiftUI

struct TeamContentView: View {
    let name: String
    let logo: String?
    let country: String?
    let founded: Int?
    let venueName: String?
    let venueCity: String?
    let venueCapacity: Int?
    let venueSurface: String?
    let venueImageUrl: String?
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TeamHeaderView(name: name, logo: logo)
                TeamDetailsView(country: country, founded: founded)
                TeamVenueView(
                    name: venueName,
                    city: venueCity,
                    capacity: venueCapacity,
                    surface: venueSurface,
                    imageUrl: venueImageUrl
                )
            }
            .padding()
        }
    }
}
