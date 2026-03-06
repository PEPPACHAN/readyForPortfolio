






import SwiftUI

enum ActionMode {
    case transcribe
    case enhance
}

final class MainViewModel: ObservableObject {
    @Published var selectedMode: ActionMode = .transcribe
    @Published var searchText: String = ""
    @Published var selectedTab: MainTab = .home
    
    enum MainTab {
        case home
        case settings
    }
}
