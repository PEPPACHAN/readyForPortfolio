






import SwiftUI

@main
struct AINoteTakerApp: App {
    let persistenceController = PersistenceController.shared
    @AppStorage("language") private var language = "en"

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)
                .onAppear{
                    if language == "" {
                        language = Locale.current.languageCode ?? "en"
                    }
                }
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
