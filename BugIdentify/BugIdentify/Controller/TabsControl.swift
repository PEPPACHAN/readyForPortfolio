
import Foundation
import SwiftUI

final class TabsControl: ObservableObject {
    @AppStorage("isFirstLaunch") private var isFirstLaunch: Bool = true
    @Published var tab: TabsList = .main
    
    init () {
        isFirst()
    }
    
    private func isFirst() {
        if isFirstLaunch {
            tab = .pw
        } else {
            tab = .main
        }
    }
    
    func closeOnboard() {
        isFirstLaunch = false
        tab = .main
    }
    
    enum TabsList {
        case main
        case pw
    }
    
    
}
