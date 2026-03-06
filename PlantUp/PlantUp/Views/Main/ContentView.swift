






import SwiftUI
import CoreData



struct ContentView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \FlowerInfo.timestamp, ascending: true)],
        animation: .default)
    private var notes: FetchedResults<FlowerInfo>
    
    @AppStorage("isFirstAppear") private var isFirstAppear = true

    var body: some View {
        ZStack {
            
            MainPage()
            
            if isFirstAppear {
                OnboardFirstPage()
            }
            
        }
        .colorScheme(.light)
        
    }
}


#Preview {
    ContentView()
}
