import SwiftUI

struct MatchDetailView: View {
    let match: Match
    @StateObject private var vm = MatchDetailViewModel()
    
    var body: some View {
        ZStack {
            Color(red: 0.9, green: 0.9, blue: 0.9)
                .ignoresSafeArea()
            VStack(spacing: 0) {
                header
                tabPicker
                Divider()
                contentSection
                    .task { await vm.loadAllDetails(for: match.id) }
                    .background(Color(red: 0.95, green: 0.95, blue: 0.95))
            }
            .navigationTitle("\(match.homeTeam) vs \(match.awayTeam)")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var header: some View {
        HStack(spacing: 20) {
            Spacer()
            TeamLogoPlaceholder(imageUrl: match.homeTeamLogo)
                .frame(width: 60, height: 60)
            HStack(spacing: 15) {
                Text(String(match.homeScore ?? 0))
                    .font(.system(size: 40, weight: .bold))
                ZStack {
                    Capsule()
                        .fill(Color.green.opacity(0.2))
                        .frame(width: 70, height: 30)
                    Text(headerDisplay)
                        .font(.system(size: 14))
                }
                Text(String(match.awayScore ?? 0))
                    .font(.system(size: 40, weight: .bold))
            }
            TeamLogoPlaceholder(imageUrl: match.awayTeamLogo)
                .frame(width: 60, height: 60)
            Spacer()
        }
        .padding(.vertical, 20)
        .background(Color.white)
    }
    
    private var tabPicker: some View {
        Picker("", selection: $vm.selectedTab) {
            ForEach(MatchDetailViewModel.Tab.allCases) { tab in
                Text(tab.rawValue).tag(tab)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding(.horizontal)
        .padding(.bottom, 8)
        .background(Color.white)
    }
    
    @ViewBuilder
    private var contentSection: some View {
        switch vm.selectedTab {
        case .events:       eventsContent
        case .lineups:      lineupsContent
        case .statistics:   statisticsContent
        }
    }
    
    @ViewBuilder
    private var eventsContent: some View {
        if vm.isLoadingEvents {
            Spacer()
            ProgressView("Loading events…")
            Spacer()
        } else if let msg = vm.errorMessage {
            Text("Error: \(msg)")
                .foregroundColor(.red)
                .padding()
        } else if vm.events.isEmpty {
            Spacer()
            Text("Events not Available")
                .font(.headline)
                .foregroundColor(.gray)
                .padding(40)
            Spacer()
        } else {
            ScrollView {
                ZStack(alignment: .top) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 1)
                        .padding(.leading, 60)
                    VStack(spacing: 0) {
                        Spacer().frame(height: 10)
                        ForEach(vm.events) { event in
                            TimelineEvent(event: event)
                        }
                        Spacer().frame(height: 20)
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private var lineupsContent: some View {
        if vm.isLoadingLineups {
            ProgressView("Loading lineups…").padding()
        } else if vm.lineups.count < 2 {
            Spacer()
            Text("Lineups not Available")
                .font(.headline)
                .foregroundColor(.gray)
                .padding(40)
            Spacer()
        } else {
            let home = vm.lineups[0]
            let away = vm.lineups[1]
            
            ScrollView {
                VStack(spacing: 16) {
                    // Starting XI
                    Text("Starting 11")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                    ForEach(Array(zip(home.startXI ?? [], away.startXI ?? [])),
                            id: \.0.player.id) { leftEntry, rightEntry in
                        HStack {
                            homePlayerCell(leftEntry)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            awayPlayerCell(rightEntry)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    
                    Text("Substitutes")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                    ForEach(Array(zip(home.substitutes ?? [], away.substitutes ?? [])),
                            id: \.0.player.id) { leftEntry, rightEntry in
                        HStack {
                            homePlayerCell(leftEntry)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            awayPlayerCell(rightEntry)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    
                    Text("Coach")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                    HStack {
                        coachView(home.coach, isHome: true)
                        Spacer()
                        coachView(away.coach, isHome: false)
                    }
                }
                .padding()
            }
        }
    }
    
    @ViewBuilder
    private var statisticsContent: some View {
        if vm.isLoadingStatistics {
            ProgressView("Loading statistics…").padding()
        } else {
            let blocks = vm.statistics
            if blocks.count < 2 {
                Spacer()
                Text("Statistics not Available")
                    .font(.headline)
                    .foregroundColor(.gray)
                    .padding(40)
                Spacer()
            } else {
                let homeStats = blocks[0].statistics ?? []
                let awayStats = blocks[1].statistics ?? []
                let types = homeStats.map(\.type)
                    .filter { !["expected_goals", "goals_prevented"].contains($0) }
                
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(types, id: \.self) { type in
                            let hVal = homeStats.first(where: { $0.type == type })?.value ?? "-"
                            let aVal = awayStats.first(where: { $0.type == type })?.value ?? "-"
                            HStack {
                                // fixed‐width left
                                Text(hVal)
                                    .font(.headline)
                                    .frame(width: 40, alignment: .leading)
                                // center fills
                                Text(type)
                                    .font(.body)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                // fixed‐width right
                                Text(aVal)
                                    .font(.headline)
                                    .frame(width: 40, alignment: .trailing)
                            }
                        }
                        
                    }
                    .padding()
                }
            }
        }
    }
    
    // left side: image then text
    private func homePlayerCell(_ entry: MatchDetailAPIModel.Response.Lineup.PlayerEntry) -> some View {
        let pid = entry.player.id
        let photo = pid.flatMap { vm.photoMap[$0] ?? nil }
        return HStack(spacing: 8) {
            PlayerPhotoPlaceholder(url: photo)
                .frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.player.name ?? "-")
                    .lineLimit(1)
                    .font(.caption)
                Text("\(positionName(entry.player.pos)) #\(entry.player.number ?? 0)")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
    }
    
    // right side: text then image
    private func awayPlayerCell(_ entry: MatchDetailAPIModel.Response.Lineup.PlayerEntry) -> some View {
        let pid = entry.player.id
        let photo = pid.flatMap { vm.photoMap[$0] ?? nil }
        return HStack(spacing: 8) {
            VStack(alignment: .trailing, spacing: 2) {
                Text(entry.player.name ?? "-")
                    .lineLimit(1)
                    .font(.caption)
                Text("\(positionName(entry.player.pos)) #\(entry.player.number ?? 0)")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            PlayerPhotoPlaceholder(url: photo)
                .frame(width: 32, height: 32)
        }
    }
    
    
    private func coachView(_ coach: MatchDetailAPIModel.Response.Lineup.Coach?, isHome: Bool) -> some View {
        HStack {
            if isHome {
                PlayerPhotoPlaceholder(url: coach?.photo)
                    .frame(width: 32, height: 32)
                Text(coach?.name ?? "-")
                    .font(.caption)
            } else {
                Text(coach?.name ?? "-")
                    .font(.caption)
                PlayerPhotoPlaceholder(url: coach?.photo)
                    .frame(width: 32, height: 32)
            }
        }
    }
    
    private func positionName(_ code: String?) -> String {
        switch code {
        case "G": return "Goalkeeper"
        case "D": return "Defender"
        case "M": return "Midfielder"
        case "F": return "Forward"
        default:  return "-"
        }
    }
    
    private var headerDisplay: String {
        if match.isLive {
            let base = "\(match.time ?? 0)'"
            if let extra = match.extraTime { return base + "+\(extra)" }
            return base
        } else if match.isFinished {
            return match.status
        } else {
            return match.dateHours ?? ""
        }
    }
}
