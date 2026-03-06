






import Foundation


struct RegisterUserRequest: Codable {
    let apphud_id: String
}


struct UserResponse: Codable, Identifiable {
    let id: String
    let apphud_id: String
    let tokens: Int
    let avatar_tokens: Int
}


struct AuthorizeUserRequest: Codable {
    let user_id: String
}


struct AuthResponse: Codable {
    let access_token: String
    let token_type: String
}

