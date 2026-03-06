






import SwiftUI

@main
struct Ai_Photo_Generator_5026App: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var page: PagesManager = .init()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(page)
        }
    }
}


final class PagesManager: ObservableObject {
    @Published var currentPage: Page = .main
    @Published var selectedCategory: EffectCategory?
    @Published var selectedEffect = ""
}

enum Page {
    case onboard
    case paywall
    case main
    case settings
    case categoryDetail
    case generating
}
