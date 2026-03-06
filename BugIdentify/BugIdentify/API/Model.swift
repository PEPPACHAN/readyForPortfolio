import Foundation


struct InsectData: Codable {
    let gptResult: GPTResult
    let result: ResultData
    
    enum CodingKeys: String, CodingKey {
        case gptResult = "gpt_result"
        case result
    }
}


struct GPTResult: Codable {
    let title: String
    let label: [String]
    let color: [String]
    let size: String
    let facts: [String]
    let didYouKnow: String
    let description: String
    let specifications: [String]
    let performance: String
    let origin: String
    let weight: String
    let scientificName: String
    let interestingFacts: [InterestingFact]
    let popularQuestions: [PopularQuestion]
    let appearance: String
    let harmful: [Harmful]
    let lifeCycle: String
    let howtoFind: String
    let wheretoFind: [WhereToFind]
    
    enum CodingKeys: String, CodingKey {
        case title, label, color, size, facts
        case didYouKnow = "didYouKnow"
        case description, specifications, performance, origin, weight
        case scientificName = "scientificName"
        case interestingFacts = "interestingFacts"
        case popularQuestions = "popularQuestions"
        case appearance, harmful
        case lifeCycle = "lifeCycle"
        case howtoFind = "howtoFind"
        case wheretoFind = "wheretoFind"
    }
}


struct InterestingFact: Codable {
    let heading: String
    let text: String
}


struct PopularQuestion: Codable {
    let heading: String
    let text: String
}


struct Harmful: Codable {
    let heading: String
    let text: String
}


struct WhereToFind: Equatable, Codable {
    let heading: String
    let text: String
}


struct ResultData: Codable {
    let result: NestedResult
    
    enum CodingKeys: String, CodingKey {
        case result
    }
}

struct NestedResult: Codable {
    let classification: Classification
    
    enum CodingKeys: String, CodingKey {
        case classification
    }
}

struct Classification: Codable {
    let suggestions: [Suggestion]
}

struct Suggestion: Codable {
    let details: Details
}

struct Details: Codable {
    let image: ImageData
}

struct ImageData: Codable {
    let value: String
}




struct Response: Codable {
    let candidates: [Candidate]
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
    let msgList: [MessageRequest]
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

