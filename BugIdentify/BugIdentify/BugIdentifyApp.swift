
import SwiftUI

@main
struct BugIdentifyApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var tab = TabsControl()
    @StateObject private var purch = PurchMan()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    let lang = Locale.current.languageCode ?? "en"
                    String.changeLG(lang: lang)
                }
                .colorScheme(.light)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(tab)
                .environmentObject(purch)
        }
    }
}
