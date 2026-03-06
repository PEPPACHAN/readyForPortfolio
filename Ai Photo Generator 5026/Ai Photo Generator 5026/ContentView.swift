






import SwiftUI
import CoreData

struct ContentView: View {
    
    @EnvironmentObject private var pages: PagesManager
    
    var body: some View {
        ZStack {
            switch pages.currentPage {
            case .onboard:
                EmptyView()
            case .paywall:
                EmptyView()
            case .main:
                MainView()
                    .transition(.move(edge: .leading))
            case .settings:
                SettingsView()
                    .transition(.move(edge: .leading))
            case .categoryDetail:
                CategoryDetailView()
                    .transition(.move(edge: .trailing))
                    .onDisappear {
                        pages.selectedCategory = nil
                    }
            }
        }
        .background(Color.mainBG)
        .animation(.spring(duration: 0.2), value: pages.currentPage)
    }
}

