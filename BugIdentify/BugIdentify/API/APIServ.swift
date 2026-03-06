import SwiftUI
import Foundation
import CoreData

func scanBug(img: UIImage, moc: NSManagedObjectContext, completion: @escaping (Result<ScanResult, Error>) -> Void) async {
    guard let url = URL(string: "api/insects") else {
        print("load failed...")
        return
    }
    
    var multipart = MultipartRequest()
    if let dataImage = img.jpegData(compressionQuality: 0.2) {
        multipart.add(
            key: "image",
            fileName: "image.jpg",
            fileMimeType: "image/jpeg",
            fileData: dataImage
        )
    }
    
    multipart.add(key: "language", value: String.lg)
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue(multipart.httpContentTypeHeadeValue, forHTTPHeaderField: "Content-Type")
    request.httpBody = multipart.httpBody
    
    do {
        let (data, _) = try await URLSession.shared.data(for: request)
        print(String(data: data, encoding: .utf8) ?? "")
        print(try JSONSerialization.jsonObject(with: data))
        
        let newResponse = try JSONDecoder().decode(InsectData.self, from: data)
        
        moc.performAndWait {
            let newHistory = HistoryDB(context: moc)
            if let dataImage = img.jpegData(compressionQuality: 0.2) {
                newHistory.img = dataImage
            }
            newHistory.titleBug = newResponse.gptResult.title
            newHistory.bugClass = newResponse.gptResult.label.first ?? ""
            newHistory.isLike = false
            newHistory.humHarm = newResponse.gptResult.harmful.last?.text ?? ""
            newHistory.plantHarm = newResponse.gptResult.harmful.first?.text ?? ""
            newHistory.adultSize = newResponse.gptResult.specifications[0]
            newHistory.timestamp = Date()
            
            var cols = ""
            for color in newResponse.gptResult.color {
                if color == newResponse.gptResult.color.last {
                    cols += color
                } else {
                    cols += color+", "
                }
            }
            newHistory.colors = cols
            
            var envs = ""
            for env in newResponse.gptResult.wheretoFind {
                if env == newResponse.gptResult.wheretoFind.last {
                    envs += env.text
                } else {
                    envs += env.text+", "
                }
            }
            newHistory.livingEnv = envs
            
            let facts = Interesting(context: moc)
            for fact in newResponse.gptResult.interestingFacts {
                facts.name = fact.heading
                facts.descr = fact.text
                facts.history = newHistory
                newHistory.addToInteresting(facts)
            }
            
            newHistory.lifeCycle = newResponse.gptResult.lifeCycle
            newHistory.appearance = newResponse.gptResult.appearance
            newHistory.descr = newResponse.gptResult.description
            newHistory.wonders = newResponse.gptResult.performance
            
            let questions = Questions(context: moc)
            for fact in newResponse.gptResult.popularQuestions {
                questions.name = fact.heading
                questions.descr = fact.text
                questions.history = newHistory
                newHistory.addToQuestions(questions)
            }
            
            let effects = Effect(context: moc)
            for effect in newResponse.gptResult.harmful {
                effects.name = effect.heading
                effects.descr = effect.text
                effects.history = newHistory
                newHistory.addToEffect(effects)
            }
            
            newHistory.whereToFind = newResponse.gptResult.howtoFind
            
            let photos = Photos(context: moc)
            for photo in newResponse.result.result.classification.suggestions {
                photos.image = photo.details.image.value
                photos.history = newHistory
                newHistory.addToPhotos(photos)
            }
            
            do {
                try moc.save()
                completion(.success(fillModel(history: newHistory)))
            } catch {
                completion(.failure(error))
                print("moc: ", error.localizedDescription)
            }
            
        }
        
    } catch {
        completion(.failure(error))
        print("session err ", error)
    }
}

func sendMessageToServer(messages: [MessageModel], optionalPrompt: String?) async -> Response? {
    
    let messageReq = messages.compactMap({MessageRequest(from: $0)})
    print("language ", String.lg)
    let reqModel = RequestModel(loc: String.lg, msgList: messageReq)
    let jsonEncoder = JSONEncoder()
    if let jsonRequest = try? jsonEncoder.encode(reqModel) {
        let postData = jsonRequest
        
        var request = URLRequest(url: URL(string: "api/talk")!, timeoutInterval: Double.infinity)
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
