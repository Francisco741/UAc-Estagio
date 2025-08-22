import Foundation

protocol ModelDecodable {
    func model<APIModel: Decodable>(from data: Data, as type: APIModel.Type) throws -> APIModel
}

extension ModelDecodable {
    func model<APIModel: Decodable>(from data: Data, as type: APIModel.Type) throws -> APIModel {
        do {
            return try JSONDecoder().decode(APIModel.self, from: data)
        } catch {
            throw error
        }
    }
}
