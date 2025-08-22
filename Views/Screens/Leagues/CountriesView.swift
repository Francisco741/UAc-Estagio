import SwiftUI

struct CountriesView: View {
    @State private var countries: [CountriesAPIModel.Country] = []
    @State private var errorMessage: String?
    @State private var isLoading = true
    
    let service = CountriesService(client: APIClient(session: .init(configuration: .default)))
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.9, green: 0.9, blue: 0.9)
                    .ignoresSafeArea()
                Group {
                    if let errorMessage = errorMessage {
                        Text("Error: \(errorMessage)")
                            .foregroundColor(.red)
                    } else if isLoading {
                        ProgressView("Loading countries...")
                    } else if countries.isEmpty {
                        Text("No countries found")
                            .foregroundColor(.secondary)
                    } else {
                        List(countries) { country in
                            NavigationLink(destination: LeaguesView(country: country)) {
                                HStack {
                                    Image(country.code ?? "EU")
                                        .resizable()
                                        .frame(width: 40, height: 30)
                                        .cornerRadius(4)
                                    Text(country.name)
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Leagues")
                .task { await loadCountries() }
            }
        }
    }
    
    private func loadCountries() async {
        do {
            countries = try await service.fetchCountries()
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }
}

#Preview {
    CountriesView()
}
