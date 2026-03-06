






import Foundation

struct ScanModel: Codable, Equatable {
    let item_result: [ItemResult]
    let chat_gpt: GptRes

    enum CodingKeys: String, CodingKey {
        case item_result
        case chat_gpt = "gpt_result"
    }
}

struct GptRes: Codable, Equatable {

    let title: String
    let label: [String]?
    let price: String
    let description: String
    let facts: [String]
    let didYouKnow: String

    enum CodingKeys: String, CodingKey {
        case title
        case label
        case price
        case description
        case facts
        case didYouKnow
    }
}

struct ItemResult: Codable, Equatable {
    let title: String
    let link: String
    let source: String?
    let source_icon: String?
    let thumbnail: String?

    enum CodingKeys: String, CodingKey {

        case title = "title"
        case link = "link"
        case source = "source"
        case source_icon = "source_icon"
        case thumbnail = "imageUrl"
    }
}
