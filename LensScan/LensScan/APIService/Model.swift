






import Foundation

struct Response: Codable {
    let text: String
}




struct Candidate: Codable {
    let content: Content
}

struct Content: Codable {
    let parts: [Parts]
}

struct Parts: Codable {
    let text: String
}


struct RequestModel: Codable {
    let loc: String
    let msglist: [MessageRequest]
}


struct MessageModel: Hashable, Codable {
    let id: UUID
    let text: String
    let timestamp: Date
    let imageData: Data?
    let userMessage: Bool
    var isAiWritingProcess: Bool
}

struct MessageRequest: Codable {
    let role: String
    let parts: [Part]
    init(from message: MessageModel) {
        self.role = message.userMessage ? "user" : "model"
        var inlineData: InlineData?
        if let imgData = message.imageData {
            inlineData = InlineData(mimeType: "image/jpeg", data: imgData.base64EncodedString())
        }
        var parts = [Part(text: message.text, inlineData: nil)]
        if let inlineData {
            parts.append(Part(text: nil, inlineData: inlineData))
        }
        self.parts = parts

    }
}

struct Part: Codable {
    let text: String?
    let inlineData: InlineData?

    enum CodingKeys: String, CodingKey {
        case text
        case inlineData = "inline_data"
    }
}

struct InlineData: Codable {
    let mimeType, data: String

    enum CodingKeys: String, CodingKey {
        case mimeType = "mime_type"
        case data
    }
}

