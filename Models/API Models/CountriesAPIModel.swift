import Foundation

// MARK: - CountriesAPIModel
struct CountriesAPIModel: Decodable {
    let get: String
    let parameters: [String]
    let errors: [String]
    let results: Int
    let paging: PagingAPIModel
    let response: [Country]
    
    // MARK: - Country
    struct Country: Decodable, Identifiable {
        let name: String
        let code: String?
        let flag: String?
        
        var id: String { code ?? name }
    }
}
