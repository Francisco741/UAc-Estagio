import SwiftUI

struct LeagueSection: View {
    let league: String
    let matches: [Match]
    let isExpanded: Bool
    let toggleExpanded: () -> Void
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white)
            
            VStack(spacing: 0) {
                HStack {
                    if matches.first?.leagueCountry == "World" {
                        Image(systemName: "globe")
                            .font(.system(size: 16))
                            .foregroundColor(.black)
                    } else if
                        let rawFlag = matches.first?.leagueCountryFlag,
                        let code = URL(string: rawFlag)?
                            .lastPathComponent
                            .replacingOccurrences(of: ".svg", with: "")
                            .uppercased()
                    {
                        Image(code)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 15)
                            .cornerRadius(2)
                    }
                    
                    Text(league)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Button(action: toggleExpanded) {
                        HStack(spacing: 4) {
                            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        }
                        .foregroundColor(.black)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                
                if isExpanded {
                    VStack(spacing: 10) {
                        ForEach(matches, id: \.id) { match in
                            NavigationLink(destination: MatchDetailView(match: match)) {
                                GameScoreCard(match: match)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal, 6)
                    }
                    .padding(.bottom, 6)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.bottom, 2)
    }
}
