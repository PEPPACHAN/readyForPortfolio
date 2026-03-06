






import SwiftUI

struct ContentView: View {
    @AppStorage("isFirstAppear") private var isFirstAppear = true
    
    var body: some View {
        ZStack {
            if isFirstAppear {
                Onboard()
            } else {
                MainPage()
            }
        }
        .onAppear {
            Task {
                do {
                    try await PurchaseManager.shared.loadProducts()
                } catch {
                    print(error.localizedDescription)
                }
            }
        }
        
    }
}

#Preview {
    ContentView()
}
