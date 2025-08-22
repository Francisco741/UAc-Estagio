import SwiftUI

struct GameScoreCard: View {
    let match: Match
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(red: 0.95, green: 0.95, blue: 0.95))
            
            VStack(spacing: 8) {
                HStack {
                    TeamLogoPlaceholder(imageUrl: match.homeTeamLogo)
                    
                    Spacer()
                    
                    if match.isUpcoming {
                        Text(match.dateHours ?? "")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.black)
                    } else {
                        HStack(spacing: 4) {
                            Text(match.homeScore.map(String.init) ?? "0")
                            Text("-")
                            Text(match.awayScore.map(String.init) ?? "0")
                        }
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.black)
                    }
                    
                    Spacer()
                    
                    TeamLogoPlaceholder(imageUrl: match.awayTeamLogo)
                    
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                
                HStack {
                    Text(match.homeTeam)
                        .font(.system(size: 14))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Group {
                        if match.isInPlay {
                            let extra = match.extraTime.map { "+\($0)" } ?? ""
                            Text("\(match.time ?? 0)'\(extra)")
                        } else {
                            Text(match.status)
                        }
                    }
                    .font(.system(size: 14))
                    .foregroundColor(.black)
                    Text(match.awayTeam)
                        .font(.system(size: 14))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(.horizontal, 16)
                
                Spacer().frame(height: 12)
            }
        }
        .frame(height: 120)
    }
}
