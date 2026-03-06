






import Foundation
import SwiftUI

class APIService: ObservableObject {
    static let shared = APIService()
    
    @Published var resultURL: URL?
    @Published var vidCount: Int = 0
    @Published var videos1: [Model1Part:[String]] = [:]
    @Published var videos2: [Model2Part:[String]] = [:]
    @Published var videos3: [Model3Part:[String]] = [:]
    
    private var downloadTask: Task<Void, Never>?
    
    private init() {}
    
    func getVideo(model: String, reaction: String, bodyPart: String) {
        print(model, reaction, bodyPart)
        guard let url = URL(string: "api/") else { return }
        
        var request = URLRequest(url: url, timeoutInterval: Double.infinity)
        request.httpMethod = "POST"
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data else {
                print(String(describing: error))
                return
            }
            print(String(data: data, encoding: .utf8))
            
            let decoder = JSONDecoder()
            
            do {
                let result = try decoder.decode(VideoData.self, from: data)
                guard let videoUrl = URL(string: result.videoURL) else { return }
                self.resultURL = videoUrl
            } catch {
                print("cannot decode video \(error.localizedDescription)")
            }
        }
        
        task.resume()
    }
    
    
    func videosCount(model: String) -> Int {
        var result: [String] = []
        
        let fileManager = FileManager.default
        let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
        let modelPath = "\(documentsPath)/\(model)"
        
        if !FileManager.default.fileExists(atPath: modelPath) {
            try? FileManager.default.createDirectory(atPath: modelPath, withIntermediateDirectories: true)
        }
        
        do {
            let files = try fileManager.contentsOfDirectory(atPath: modelPath)
            
            result = files.filter { $0.hasSuffix(".mp4") }
        } catch {
            print("Ошибка чтения файлов из папки модели: \(error)")
        }
        
        return result.count
    }
    
    func loadVideosFromDocs(model: String) {
        var result: [String] = []
        
        let fileManager = FileManager.default
        let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
        let modelPath = "\(documentsPath)/\(model)"
        print(documentsPath)
        if !FileManager.default.fileExists(atPath: modelPath) {
            try? FileManager.default.createDirectory(atPath: modelPath, withIntermediateDirectories: true)
        }
        
        do {
            let files = try fileManager.contentsOfDirectory(atPath: modelPath)
            
            result = files.filter { $0.hasSuffix(".MP4") }
          
        } catch {
            print("Ошибка чтения файлов из папки модели: \(error)")
        }
        
        for name in result {
            switch model {
            case "model1":
                if let category = Model1Part(from: name) {
                    self.videos1[category, default: []].append(name)
                    
                } else {
                    print("no cat \(model)")
                }
                
            case "model2":
                if let category = Model2Part(from: name) {
                    self.videos2[category, default: []].append(name)
                    
                } else {
                    print("no cat \(model)")
                }
                
            case "model3":
                if let category = Model3Part(from: name) {
                    self.videos3[category, default: []].append(name)
                    
                } else {
                    print("no cat \(model)")
                }
                
                
            default:
                print("no model")
                break
                
            }
        }
        
    }
    
    let queue = DispatchQueue(label: "com.video", qos: .default)
    
    func saveVideoToDocs(model: String, name: String) async throws {
        let urlString = "api/)"
        
        guard let url = URL(string: urlString) else {
            throw NSError(domain: "Invalid URL", code: -1)
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 300
        
        let maxRetries = 15
        var currentRetry = 0
        
        while currentRetry < maxRetries {
            do {
                let (data, _) = try await URLSession.shared.data(for: request)
                let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
                let filePath = "\(documentsPath)/\(model)/\(name)"
                
                try data.write(to: URL(fileURLWithPath: filePath))
                
                DispatchQueue.main.async {
                    switch model {
                    case "model1":
                        if let category = Model1Part(from: name) {
                            self.videos1[category, default: []].append(name)
                            self.vidCount += 1
                        }
                    case "model2":
                        if let category = Model2Part(from: name) {
                            self.videos2[category, default: []].append(name)
                            self.vidCount += 1
                        }
                    case "model3":
                        if let category = Model3Part(from: name) {
                            self.videos3[category, default: []].append(name)
                            self.vidCount += 1
                        }
                    default:
                        print("no model")
                    }
                }
                return
            } catch {
                currentRetry += 1
                if currentRetry == maxRetries {
                    throw error
                }
                try await Task.sleep(nanoseconds: UInt64(1_000_000_000 * currentRetry))
            }
        }
    }
    
    func cancelDownloads() {
        downloadTask?.cancel()
        downloadTask = nil
    }
    
    func saveVideosInParallel(model: String, names: [String]) async {

        cancelDownloads()
        

        downloadTask = Task {
            await withTaskGroup(of: Void.self) { group in
                for (index, name) in names.enumerated() {

                    if Task.isCancelled { break }
                    

                    let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
                    let filePath = "\(documentsPath)/\(model)/\(name)"
                    if FileManager.default.fileExists(atPath: filePath) {

                        DispatchQueue.main.async {
                            switch model {
                            case "model1":
                                if let category = Model1Part(from: name) {
                                    self.videos1[category, default: []].append(name)
                                    self.vidCount += 1
                                }
                            case "model2":
                                if let category = Model2Part(from: name) {
                                    self.videos2[category, default: []].append(name)
                                    self.vidCount += 1
                                }
                            case "model3":
                                if let category = Model3Part(from: name) {
                                    self.videos3[category, default: []].append(name)
                                    self.vidCount += 1
                                }
                            default:
                                print("no model")
                            }
                        }
                        continue
                    }
                    

                    if index > 0 {
                        try? await Task.sleep(nanoseconds: UInt64(Double.random(in: 1...5) * 1_000_000_000))
                    }
                    
                    group.addTask {
                        do {
                            try await self.saveVideoToDocs(model: model, name: name)
                        } catch {
                            print("Error downloading video \(name): \(error.localizedDescription)")
                        }
                    }
                }
            }
        }
        

        await downloadTask?.value
    }
    
    enum Model1Part:String,CaseIterable  {
        case right_leg
        case right_hand
        case left_hand
        case left_leg
        case uncategorized
        
        init?(from name: String) {
            var result = Model1Part.right_leg
            for value in Model1Part.allCases {
                if name.contains(value.rawValue) {
                    result = value
                    self = result
                    return
                } else {
                    result = .uncategorized
                }
            }
            
            self = result
        }
    }
    enum Model2Part:String,CaseIterable  {
        case chest
        case face
        case left_hand
        case left_leg
        case neck
        case pusy
        case right_hand
        case right_leg
        case uncategorized
        
        init?(from name: String) {
            var result = Model2Part.chest
            for value in Model2Part.allCases {
                if name.contains(value.rawValue) {
                    result = value
                    self = result
                    return
                } else {
                    result = .uncategorized
                }
            }
            
            self = result
        }
    }
    enum Model3Part:String,CaseIterable  {
        case belly
        case chest
        case left_hand
        case left_leg
        case pusy
        case right_hand
        case right_leg
        case right_shoulder
        case uncategorized
        
        init?(from name: String) {
            var result = Model3Part.belly
            for value in Model3Part.allCases {
                if name.contains(value.rawValue) {
                    result = value
                    self = result
                    return
                } else {
                    result = .uncategorized
                }
            }
            
            self = result
        }
    }
    
    struct Categories: Codable {
        let mp4_files: [String]
    }
    
    let qos = DispatchQueue(label: "com.categories", qos: .default)
    
    func getCategories(model: String, completion: @escaping (Result<[String], Error>) -> Void) {
        var cat: [String] = []
        
        qos.async {
            if let url = URL(string: "api/") {
                let data = NSData(contentsOf: url) as Data?
                
                if let data = data {
                    do {
                        let categories = try JSONDecoder().decode(Categories.self, from: data)
                        cat = categories.mp4_files
                        
                        print(cat)
                        completion(.success(cat))
                    } catch {
                        completion(.failure(error))
                    }
                }
            }
        }
        
    }
    
    func isVideoDownloaded(model: String, name: String) -> Bool {
        let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
        let filePath = "\(documentsPath)/\(model)/\(name)"
        return FileManager.default.fileExists(atPath: filePath)
    }
    
}
