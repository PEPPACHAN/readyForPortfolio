






import Foundation

func sendMessageToServer(messages: [MessageModel], optionalPrompt: String?) async -> Response? {
    
    let messageRequestModel = messages.compactMap({MessageRequest(from: $0)})
    print("language ", String.lang)
    let requestModel = RequestModel(loc: String.lang, msglist: messageRequestModel)
    let jsonEncoder = JSONEncoder()
    if let jsonRequest = try? jsonEncoder.encode(requestModel) {

        let postData = jsonRequest
        
        var request = URLRequest(url: URL(string: "api")!, timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.httpMethod = "POST"
        request.httpBody = postData
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            if let JSONString = String(data: data, encoding: String.Encoding.utf8) {
                print("json ", JSONString)
            }
            let responseMod: Response = try JSONDecoder().decode(Response.self, from: data)
            print("respMod ", responseMod)
            return responseMod
        } catch {
            
            print("api error ", error)
        }
        return nil
        
    }
    return nil
}

