import SwiftUI

struct SearchView: View {
    @State private var searchText = ""
    @State private var results: [SearchAPIModel.Response] = []
    private let searchService = SearchService(client: APIClient(session: .shared))
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.9, green: 0.9, blue: 0.9)
                    .ignoresSafeArea()
                List(results, id: \.team.id) { item in
                    NavigationLink(value: item.team.id) {
                        HStack(spacing: 12) {
                            TeamLogoPlaceholder(imageUrl: item.team.logo)
                                .frame(width: 40, height: 40)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.team.name)
                                    .font(.headline)
                                Text(item.team.country ?? "")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
                .searchable(text: $searchText, prompt: "Search teams")
                .onSubmit(of: .search) {
                    Task {
                        do {
                            results = try await searchService.searchTeams(named: searchText)
                        } catch {
                            print("Search error: \(error)")
                        }
                    }
                }
                .navigationTitle("Search")
                .navigationDestination(for: Int.self) { teamId in
                    TeamView(teamId: teamId)
                }
            }
        }
    }
}
