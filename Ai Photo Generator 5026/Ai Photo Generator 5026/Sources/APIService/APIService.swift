







import Foundation


class APIService {
    static let shared = APIService()
    
    private let baseURL = "https://example.com/api"
    
    private init() {}
    







    func getImageTemplates(
        lang: String = "en",
        gender: String? = nil,
        showAll: Bool = false
    ) async throws -> [ImageTemplateModel] {

        var urlComponents = URLComponents(string: "\(baseURL)/")!
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "lang", value: lang),
            URLQueryItem(name: "showAll", value: String(showAll))
        ]
        
        if let gender = gender {
            queryItems.append(URLQueryItem(name: "gender", value: gender))
        }
        
        urlComponents.queryItems = queryItems
        
        guard let url = urlComponents.url else {
            throw APIError.invalidURL
        }
        

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        


        

        let (data, response) = try await URLSession.shared.data(for: request)
        

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }
        

        let decoder = JSONDecoder()
        do {
            let templates = try decoder.decode([ImageTemplateModel].self, from: data)
            return templates
        } catch {
            print("Decoding error: \(error)")
            throw APIError.decodingError(error)
        }
    }
    




    func getEffects(
        lang: String = "en",
        gender: String = "m"
    ) async throws -> [EffectCategory] {

        var urlComponents = URLComponents(string: "\(baseURL)/")!
        urlComponents.queryItems = [
            URLQueryItem(name: "lang", value: lang)
        ]
        
        guard let url = urlComponents.url else {
            throw APIError.invalidURL
        }
        

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        

        let (data, response) = try await URLSession.shared.data(for: request)
        

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }
        

        let decoder = JSONDecoder()
        do {
            let categories = try decoder.decode([EffectCategory].self, from: data)
            return categories
        } catch {
            print("Decoding error: \(error)")
            throw APIError.decodingError(error)
        }
    }
    




    func registerUser(apphudId: String, escaping: @escaping (UserResponse) -> Void) async throws {
        guard let url = URL(string: "\(baseURL)/users") else {
            throw APIError.invalidURL
        }
        

        let requestBody = RegisterUserRequest(apphud_id: apphudId)
        

        let encoder = JSONEncoder()
        guard let jsonData = try? encoder.encode(requestBody) else {
            throw APIError.encodingError
        }
        

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = jsonData
        

        let (data, response) = try await URLSession.shared.data(for: request)
        

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }
        

        let decoder = JSONDecoder()
        do {
            let userResponse = try decoder.decode(UserResponse.self, from: data)
            escaping(userResponse)
        } catch {
            print("Decoding error: \(error)")
            throw APIError.decodingError(error)
        }
    }
    




    func authorizeUser(userId: String) async throws -> AuthResponse {
        guard let url = URL(string: "\(baseURL)/") else {
            throw APIError.invalidURL
        }
        

        let requestBody = AuthorizeUserRequest(user_id: userId)
        

        let encoder = JSONEncoder()
        guard let jsonData = try? encoder.encode(requestBody) else {
            throw APIError.encodingError
        }
        

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = jsonData
        

        let (data, response) = try await URLSession.shared.data(for: request)
        

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }
        

        let decoder = JSONDecoder()
        do {
            let authResponse = try decoder.decode(AuthResponse.self, from: data)
            return authResponse
        } catch {
            print("Decoding error: \(error)")
            throw APIError.decodingError(error)
        }
    }
    
    func getUserGenerations(
        count: Int = 20,
        offset: Int = 0,
        type: String = "fotobudka_effect"
    ) async throws -> [GenerationsResponse] {

        guard let token = UserDefaults.standard.string(forKey: "bearerToken"), !token.isEmpty else {
            throw APIError.unauthorized
        }
        

        var urlComponents = URLComponents(string: "\(baseURL)/me")!
        urlComponents.queryItems = [
            URLQueryItem(name: "count", value: String(count)),
            URLQueryItem(name: "offset", value: String(offset)),
            URLQueryItem(name: "type", value: type)
        ]
        
        guard let url = urlComponents.url else {
            throw APIError.invalidURL
        }
        

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        

        let (data, response) = try await URLSession.shared.data(for: request)
        

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        

        if httpResponse.statusCode == 403 {
            throw APIError.unauthorized
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }
        

        let decoder = JSONDecoder()
        do {
            let generationsResponse = try decoder.decode([GenerationsResponse].self, from: data)
            return generationsResponse
        } catch {
            print("Decoding error: \(error)")
            throw APIError.decodingError(error)
        }
    }
    
}


enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case encodingError
    case unauthorized
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Неверный URL"
        case .invalidResponse:
            return "Неверный ответ от сервера"
        case .httpError(let statusCode):
            return "HTTP ошибка: \(statusCode)"
        case .decodingError(let error):
            return "Ошибка декодирования: \(error.localizedDescription)"
        case .encodingError:
            return "Ошибка кодирования данных"
        case .unauthorized:
            return "Требуется авторизация"
        }
    }
}

