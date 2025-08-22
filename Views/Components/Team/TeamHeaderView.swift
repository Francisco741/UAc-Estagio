//
//  TeamHeaderView.swift
//  ScoreSync
//
//  Created by Arruda, Francisco on 27/06/2025.
//

import Foundation
import SwiftUI

struct TeamHeaderView: View {
    let name: String
    let logo: String?
    
    var body: some View {
        HStack(spacing: 12) {
            TeamLogoPlaceholder(imageUrl: logo)
                .frame(width: 50, height: 50)
            Text(name)
                .font(.largeTitle)
                .bold()
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
