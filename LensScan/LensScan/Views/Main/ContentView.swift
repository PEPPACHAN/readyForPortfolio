






import SwiftUI
import CoreData

struct ContentView: View {
    
    @EnvironmentObject private var tabs: TabSettings
    @State private var isLoading = true
    
    var body: some View {
        ZStack {
            
            switch tabs.state {
            case .home:
                MainPage()
            case .onboard:
                Onboard()
            case .paywall:
                Paywall()
            case .tutorial:
                TutorialView()
            }
            
            if isLoading {
                Loading(isLoading: $isLoading)
            }
            
        }
        .onAppear {
            PurchaseManager.shared
        }
    }
    
}


#Preview {
    ContentView()
        .environmentObject(TabSettings())
}


