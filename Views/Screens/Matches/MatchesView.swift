import SwiftUI

extension MatchesView {
    private var sortedLeagueNames: [String] {
        leagueGroups.keys.sorted { lhs, rhs in
            let lhsCountry = leagueGroups[lhs]?.first?.leagueCountry ?? ""
            let rhsCountry = leagueGroups[rhs]?.first?.leagueCountry ?? ""
            if lhsCountry != rhsCountry {
                return lhsCountry < rhsCountry
            }
            return lhs < rhs
        }
    }
    
    private var currentTargetDate: Date {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        switch selectedTab {
        case 0: return calendar.date(byAdding: .day, value: -1, to: today)!
        case 1: return today
        case 2: return calendar.date(byAdding: .day, value:  1, to: today)!
        default: return today
        }
    }
}

struct MatchesView: View {
    @State private var selectedTab = 1
    @State private var expandedLeagues: Set<String> = []
    @StateObject private var vm = MatchesViewModel()
    
    private var filteredMatches: [Match] {
        let calendar = Calendar.current
        let date = currentTargetDate
        return vm.matches.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    private var leagueGroups: [String: [Match]] {
        Dictionary(grouping: filteredMatches, by: \.league)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.9, green: 0.9, blue: 0.9)
                    .ignoresSafeArea()
                
                VStack(spacing: 10) {
                    // Day tabs
                    HStack(spacing: 30) {
                        TabButton(title: "Yesterday", isSelected: selectedTab == 0) {
                            selectedTab = 0
                        }
                        TabButton(title: "Today",     isSelected: selectedTab == 1) {
                            selectedTab = 1
                        }
                        TabButton(title: "Tomorrow",  isSelected: selectedTab == 2) {
                            selectedTab = 2
                        }
                    }
                    
                    // Body
                    if vm.isLoading {
                        Spacer()
                        ProgressView("Loading matches…")
                        Spacer()
                    } else if let msg = vm.errorMessage {
                        Text("Error: \(msg)")
                            .foregroundColor(.red)
                            .padding()
                    } else {
                        ScrollView {
                            VStack(spacing: 4) {
                                ForEach(sortedLeagueNames, id: \.self) { league in
                                    LeagueSection(
                                        league: league,
                                        matches: leagueGroups[league] ?? [],
                                        isExpanded: expandedLeagues.contains(league),
                                        toggleExpanded: {
                                            if expandedLeagues.contains(league) {
                                                expandedLeagues.remove(league)
                                            } else {
                                                expandedLeagues.insert(league)
                                            }
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                        .refreshable {
                            await vm.loadFixtures(on: currentTargetDate)
                        }
                    }
                }
                .padding(.top)
            }
            .navigationTitle("Matches")
            .task {
                await vm.loadFixtures(on: currentTargetDate)
            }
            .onChange(of: selectedTab) { _, _ in
                expandedLeagues.removeAll()
                Task { await vm.loadFixtures(on: currentTargetDate) }
            }
        }
    }
}

#Preview {
    MatchesView()
}
