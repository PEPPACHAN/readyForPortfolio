






import SwiftUI

@main
struct DescriptAI_5028App: App {
    @AppStorage("isOnboard") private var isOnboard: Bool = true
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var pageManager = PageManager()
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    if isOnboard {
                        pageManager.selectedPage = .onboard
                    } else {
                        pageManager.selectedPage = .main
                    }
                }
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(pageManager)
        }
    }
}


final class PageManager: ObservableObject {
    @Published var selectedPage: Pages = .onboard
    @Published var selectedFile: File?
    @Published var playerActionMode: ActionMode = .transcribe
    @Published var selectedTranscripts: [Transcript] = []
    
    enum Pages {
        case onboard
        case paywall
        case main
        case player
        case transcription
        case error
        case editText
        case rateUs
    }
}
