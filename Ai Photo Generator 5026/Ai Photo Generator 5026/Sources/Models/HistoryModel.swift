






import Foundation


struct GenerationItem: Codable, Identifiable, Hashable {
    let id: String
    let type: String
    let status: String
    let external_id: String?
    let result: String?
    let error: String?
}


struct GenerationsResponse: Codable, Hashable {
    let items: [GenerationItem]
    let total: Int
}
