import SwiftUI

struct LiveMatchesView: View {
    @StateObject private var vm = LiveMatchesViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.9, green: 0.9, blue: 0.9)
                    .ignoresSafeArea()

                if vm.isLoading {
                    ProgressView("Loading live matches…")
                } else if let err = vm.errorMessage {
                    Text("Error: \(err)")
                        .foregroundColor(.red)
                        .padding()
                } else if vm.liveMatches.isEmpty {
                    Text("No live matches right now")
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(vm.liveMatches) { match in
                                NavigationLink(destination: MatchDetailView(match: match)) {
                                    GameScoreCard(match: match)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal)
                    }
                    .refreshable {
                        await vm.loadLiveMatches()
                    }
                }
            }
            .navigationTitle("Live Matches")
            .task {
                await vm.loadLiveMatches()
            }
        }
    }
}

#Preview {
    LiveMatchesView()
}
