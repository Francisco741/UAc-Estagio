import SwiftUI

struct TimelineEvent: View {
    let event: MatchEvent
    
    var body: some View {
        HStack {
            Text("\(event.time)'\(event.extra.map { "+\($0)" } ?? "")")
                .frame(width: 60, alignment: .trailing)
                .foregroundColor(.gray)
            
            VStack(spacing: 0) {
                HStack {
                    Image(systemName: headerIconName)
                        .font(.system(size: 16))
                        .foregroundColor(headerIconColor)
                    
                    Text(titleText)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(event.isGoal ? .white : .black)
                    
                    Spacer()
                    
                    if let logoUrl = event.teamLogo {
                        TeamLogoPlaceholder(imageUrl: logoUrl, size: 20)
                    }
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 10)
                .background(event.isGoal
                            ? Color.green
                            : (event.isCard
                               ? Color.yellow.opacity(0.2)
                               : Color.gray.opacity(0.2)))
                
                if event.isSubst {
                    substitutionBody
                } else {
                    genericBody
                }
            }
            .background(Color.white)
            .cornerRadius(8)
            .shadow(radius: 1)
        }
        .padding(.vertical, 6)
    }
    
    private var headerIconName: String {
        if event.isSubst {
            return "arrow.up.arrow.down"
        } else {
            switch event.eventType {
            case "Goal": return "soccerball"
            case "Card": return "rectangle.fill"
            case "Var":  return "exclamationmark.circle"
            default:     return "questionmark"
            }
        }
    }
    
    private var headerIconColor: Color {
        if event.isSubst {
            return .black
        }
        switch event.eventType {
        case "Goal": return .white
        case "Card": return .yellow
        case "Var":  return .orange
        default:     return .gray
        }
    }
    
    private var titleText: String {
        switch event.eventType {
        case "Goal": return "GOAL!"
        case "Card": return "Yellow Card"
        case "subst": return "Substitution"
        case "Var": return "VAR Review"
        default: return event.eventType
        }
    }
    
    private var substitutionBody: some View {
        VStack(spacing: 8) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.green)
                        .frame(width: 38, height: 24)
                    Text("IN")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
                Text(event.playerName)
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                if let url = event.playerPhoto {
                    PlayerPhotoPlaceholder(url: url)
                        .frame(width: 38, height: 38)
                }
            }
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.red)
                        .frame(width: 38, height: 24)
                    Text("OUT")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
                Text(event.assistName ?? "")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                if let url = event.assistPhoto {
                    PlayerPhotoPlaceholder(url: url)
                        .frame(width: 38, height: 38)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private var genericBody: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(event.playerName)
                    .font(.system(size: 16, weight: .bold))
                
                if let pos = event.playerPosition,
                   let num = event.playerNumber {
                    Text("\(positionText(for: pos)) #\(num)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                if let assist = event.assistName {
                    Text("Assist: \(assist)")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            Spacer()
            if let photoUrl = event.playerPhoto {
                PlayerPhotoPlaceholder(url: photoUrl)
                    .frame(width: 40, height: 40)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private func positionText(for code: String) -> String {
        switch code {
        case "G": return "Goalkeeper"
        case "D": return "Defender"
        case "M": return "Midfielder"
        case "F": return "Forward"
        default:  return code
        }
    }
}
