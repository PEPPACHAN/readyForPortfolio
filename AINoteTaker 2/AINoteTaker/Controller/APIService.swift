






import Foundation

final class APIService {
    static let shared = APIService()
    let session: URLSession
    
    init(session: URLSession = URLSession.shared) {
        self.session = session
    }
    
    func makeNote(text: String, language: String, completion: @escaping (Result<NoteAPI, Error>) -> Void) {
        let parameters = "{\n    \"text\": \"\(text)\",\n    \"language\": \"\(language)\"\n}"
        let postData = parameters.data(using: .utf8)

        var request = URLRequest(url: URL(string: "api/generate")!,timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        request.httpMethod = "POST"
        request.httpBody = postData

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            print("1.0 \(error?.localizedDescription ?? "") \(response.debugDescription)")
            
            guard let data else {
                print("1.1 \(error?.localizedDescription ?? "")")
                return
            }
            
            do {
                let decodedData = try JSONDecoder().decode(NoteAPI.self, from: data)
                
                completion(.success(decodedData))
            } catch {
                completion(.failure(error))
                print("1.2 \(error.localizedDescription)")
            }
        }
        
        task.resume()
    }
    
}
