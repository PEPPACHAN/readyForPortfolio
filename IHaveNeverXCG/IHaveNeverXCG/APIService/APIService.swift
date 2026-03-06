






import Foundation
import SwiftUI

final class APIService: ObservableObject {
    @Published var fetchData: IHNFetchAll?
    @Published var aiIsLoaded: Bool = false
    @Published var isTranslating: Bool = false
    @Published var isCardsCreated: Bool = false
    @Published var modes: [String] = []
    @AppStorage("language") private var language = ""
    let session: URLSession
    let fileName = "FetchedCards.json"
    
    static let shared = APIService()
    
    init(session: URLSession = URLSession.shared) {
        self.session = session
    }
    
    func fetchAll(lang: String){
        guard let url = URL(string: "api") else { print("url error"); return }
        
        session.dataTask(with: url) { data, _, error in
            
            if let error {
                print(error.localizedDescription)
                return
            }
            
            guard let data else {
                print("No data")
                return
            }
            
            self.decoding(data: data)
            
        }.resume()
    }
    
    func decoding(data: Data) {
        DispatchQueue.main.async {
            do {
                self.fetchData = try JSONDecoder().decode(IHNFetchAll.self, from: data)
                
                self.fetchData?.appDataValue.forEach {
                    self.modes.append($0.appCategoryTitleValue)
                }
                
                let jsonObject = try JSONSerialization.jsonObject(with: data, options: [])
                
                let jsonData = try JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted])
                
                if let fileURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent(self.fileName) {
                    
                    try jsonData.write(to: fileURL, options: [.atomicWrite])
                    print("Success: \(fileURL.path)")
                }
                
            } catch {
                print("cannot read data")
                self.fetchAll(lang: "en")
                print(error.localizedDescription)
            }
        }
    }
    
    func decodeJson() {
        
        guard let fileURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent(fileName) else {
            print("Не удалось определить путь к файлу.")
            return
        }
        
        if FileManager.default.fileExists(atPath: fileURL.path) {
            do {
                let attributes = try FileManager.default.attributesOfItem(atPath: fileURL.path)
                if let fileSize = attributes[.size] as? UInt64, fileSize > 0 {
                    let jsonData = try Data(contentsOf: fileURL)
                    print("Json ok")
                    decoding(data: jsonData)
                } else {
                    print("empty file")
                    fetchAll(lang: language)
                }
            } catch {
                print(error.localizedDescription)
                fetchAll(lang: language)
            }
        } else {
            print("No file")
            fetchAll(lang: language)
        }
    }

    
    func createAI(cardsCount: Int16, gameType: String, tags: String, lang: String, completion: @escaping (Result<AICards, Error>) -> Void){
        let body = "{\n  \"llang\": \"\(lang)\",\n  \"ptvl\": \"You are a bot for generating cards for the game truth or action. The cards should continue the context of 'I have never', continue this phrase The cards should be interesting, unusual, unique, attract the user, have a different context, depending on the category, be informal and friendly, as in a game atmosphere Answer in \(lang) language. Make \(cardsCount) cards, with the type of game \(gameType), given the \(tags). Write only a card text without 'I have never' or another words. Use only \\\\n\\\\n separating between the cards text. I don't need numerating or another separator of text before card starts. Use uppercase letter in the start of the question\",\n  \"mgarr\": \n        [\n          {\n            \"role\":\"user\",\n            \"parts\":[\n              {\n                \"text\": \"Create a cards\"\n              }\n            ]\n          }\n        ]\n}"
        
        let postBody = body.data(using: .utf8)
        
        guard let url = URL(string: "api") else { print("url error"); return }
        
        var request = URLRequest(url: url, timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = postBody
        
        session.dataTask(with: request) { data, _, error in
            if let error {
                print(error.localizedDescription)
                
                withAnimation(.easeInOut(duration: 0.3)){
                    self.aiIsLoaded = false
                }
                return
            }
            
            guard let data = data else {
                print("No data")
                
                withAnimation(.easeInOut(duration: 0.3)){
                    self.aiIsLoaded = false
                }
                return
            }
            
            DispatchQueue.main.async {
                do {
                    completion(.success(try JSONDecoder().decode(AICards.self, from: data)))
                    
                    withAnimation(.easeInOut(duration: 0.3)){
                        self.aiIsLoaded = false
                        self.isCardsCreated = true
                    }
                } catch {
                    print(error.localizedDescription)
                    
                    withAnimation(.easeInOut(duration: 0.3)){
                        self.aiIsLoaded = false
                    }
                }
            }
        }.resume()
    }
    
    


    func translateAI(lang: String, data: [String], count: Int, completion: @escaping (Result<AICards, Error>) -> Void){
        print(data)
        var bodyText = ""
        data.forEach({ item in
            if item == data.last {
                bodyText += "\(String(item))"
            } else {
                bodyText += "\(String(item))---"
            }
        })
        print(bodyText)
        
        let body = "{\n  \"llang\": \"\(lang)\",\n  \"ptvl\": \"Ты переводчик. Отправь мне только переведенный текст на \(lang) язык. Сочетание '---' является разделителем предложения. Не удаляй их. Так же не отправляй мне текст при помощи чар. Мне нужны именно строки. С учетом сказанного мной переводи предложения\",\n  \"mgarr\": \n        [\n          {\n            \"role\":\"user\",\n            \"parts\":[\n              {\n                \"text\": \"\(bodyText)\"\n              }\n            ]\n          }\n        ]\n}"
        
        let postBody = body.data(using: .utf8)
        
        guard let url = URL(string: "api") else { print("url error"); return }
        
        var request = URLRequest(url: url, timeoutInterval: Double.infinity)
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpMethod = "POST"
        request.httpBody = postBody
        
        session.dataTask(with: request) { data, _, error in
            if let error {
                print(error.localizedDescription)
                print("2")
                
                withAnimation(.easeInOut(duration: 0.3)){
                    self.isTranslating = false
                }
                return
            }
            
            guard let data = data else {
                print("No data")
                
                withAnimation(.easeInOut(duration: 0.3)){
                    self.isTranslating = false
                }
                return
            }
            print(String(data: data, encoding: .utf8) ?? "")
            print("8")
            
            DispatchQueue.main.async {
                do {
                    completion(.success(try JSONDecoder().decode(AICards.self, from: data)))
                } catch {
                    print(error.localizedDescription)
                    print("1")
                    
                    withAnimation(.easeInOut(duration: 0.3)){
                        self.isTranslating = false
                    }
                }
            }
        }.resume()
    }
}
