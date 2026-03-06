






import SwiftUI
import CoreData

struct ContentView: View {
    @EnvironmentObject private var page: PageManager
    
    var body: some View {
        ZStack {
            switch page.selectedPage {
            case .onboard:
                OnboardView()
            case .paywall:
                PaywallView()
                    .transition(.move(edge: .trailing))
            case .main:
                MainView()
            case .player:
                if let file = page.selectedFile {
                    PlayerView(file: file)
                        .transition(.move(edge: .trailing))
                }
            case .transcription:
                if let file = page.selectedFile {
                    TranscriptionView(file: file)
                }
            case .error:
                if let file = page.selectedFile {
                    ErrorView(file: file)
                }
            case .editText:
                if let _ = page.selectedFile {
                    EditTextView()
                }
            case .rateUs:
                RateUsView()
            }
        }
        .animation(.spring(duration: 0.2), value: page.selectedPage)
    }

}


#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
