






import Foundation
import SwiftUI

final class TabSettings: ObservableObject {
    @Published var state: Tabs = .home
    @AppStorage("isOnboard") private var isOnboard = true
    
    func checkOnboard() {
        if isOnboard {
            state = .onboard
        } else {
            state = .home
        }
    }
    
    enum Tabs {
        case home
        case onboard
        case paywall
        case tutorial
    }
}
