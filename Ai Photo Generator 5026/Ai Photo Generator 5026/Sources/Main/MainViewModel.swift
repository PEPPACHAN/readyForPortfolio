






import Foundation

final class MainViewModel: ObservableObject {
    @Published var selectedTab: Tab = .effects
    @Published var effectsItems: [EffectCategory] = []
    @Published var errorMessage: String? = ""
    @Published var historyItems: [GenerationsResponse] = []
    
    
    func loadEffects() {
        errorMessage = nil
        
        Task {
            do {
                let res = try await APIService.shared.getEffects()
                await MainActor.run {
                    self.effectsItems = res
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    print("getEffects error: \(error)")
                }
            }
        }
    }
    
    func loadHistory() {
        Task {
            do {
                let res = try await APIService.shared.getUserGenerations()
                await MainActor.run {
                    self.historyItems = res
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    print("getHistory error: \(error)")
                }
            }
        }
    }
    
    enum Tab {
        case effects
        case history
    }
}
