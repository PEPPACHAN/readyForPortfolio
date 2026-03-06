






import SwiftUI

@main
struct LensScanApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var tabs = TabSettings()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            
            ZStack {
                ContentView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                    .background(Color.BG)
                    .colorScheme(.light)
            }
            .environmentObject(tabs)
            .onAppear {
                String.lang = Locale.current.languageCode ?? "en"
                tabs.checkOnboard()
            }
        }
    }
}
