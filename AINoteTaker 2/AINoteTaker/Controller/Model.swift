






import Foundation

struct NoteAPI: Decodable {
    let formattedText: String
    let flashcards: [Flashcard]
    let testQuestions: [TestQuestion]

    enum CodingKeys: String, CodingKey {
        case formattedText = "formatted_text"
        case flashcards
        case testQuestions = "test_questions"
    }
}

struct Flashcard: Decodable {
    let question: String
    let answer: String
}

struct TestQuestion: Decodable {
    let question: String
    let answers: [Answer]
}

struct Answer: Decodable {
    let text: String
    let isCorrect: Bool

    enum CodingKeys: String, CodingKey {
        case text
        case isCorrect = "is_correct"
    }
}
