






import Foundation
import Combine
import SwiftUI
import SwiftOTP


final class AccountsVM: ObservableObject {
    @Published var text: String = ""
    @Published var selectedTab = false
    @Published var itemForSheet: Accounts?
    
}
