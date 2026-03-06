import Foundation
import SwiftUI

class VideoLoadingManager: ObservableObject {
    static let shared = VideoLoadingManager()
    
    private var loadingTasks: [String: Task<Void, Never>] = [:]
    private let api = APIService.shared
    
    func startLoadingVideos() {

        Task {
            await loadVideosForModel("model1")
            await loadVideosForModel("model2")
            await loadVideosForModel("model3")
        }
    }
    
    private func loadVideosForModel(_ model: String) async {

        cancelLoadingForModel(model)
        print("load vid")
        let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
        print(documentsPath)

        loadingTasks[model] = Task {
            do {
                let categories = try await getCategoriesForModel(model)
                print(categories)
                let currentCount = api.videosCount(model: model)
                
                if currentCount < categories.count {
                    let remainingVideos = Array(categories[currentCount..<categories.count])
                    await api.saveVideosInParallel(model: model, names: remainingVideos)
                } else {
                  
                }
                
                api.loadVideosFromDocs(model: model)
            } catch {
                print("Error loading videos for \(model): \(error.localizedDescription)")
            }
        }
        

        await loadingTasks[model]?.value
    }
    
    private func getCategoriesForModel(_ model: String) async throws -> [String] {
        return try await withCheckedThrowingContinuation { continuation in
            api.getCategories(model: model) { result in
                switch result {
                case .success(let categories):
                    continuation.resume(returning: categories)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func cancelLoadingForModel(_ model: String) {
        loadingTasks[model]?.cancel()
        loadingTasks[model] = nil
    }
    
    func cancelAllLoading() {
        for (model, _) in loadingTasks {
            cancelLoadingForModel(model)
        }
    }
    
    func resumeLoadingForModel(_ model: String) {
        Task {
            await loadVideosForModel(model)
        }
    }
} 
