
import SwiftUI
import CoreData

struct ContentView: View {
    @AppStorage("pw") private var pw: Bool = true
    @State private var show = true
    
    var body: some View {
        if !show {
            if pw {
                PW()
            } else {
                MainView()
            }
        } else {
            Loading(show: $show).transition(.move(edge: .trailing))
        }
    }
    
}

#Preview {
    ContentView()
        .environmentObject(PurchMan())
}
