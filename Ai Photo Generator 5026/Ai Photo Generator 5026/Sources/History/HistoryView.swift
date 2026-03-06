






import SwiftUI
import Kingfisher

struct HistoryView: View {
    
    @StateObject var vm: MainViewModel
    
    var body: some View {
        
        if !vm.historyItems.isEmpty {
            ScrollView {
                let columns = [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8)
                ]
                
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(vm.historyItems, id: \.self) { item in
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .frame(height: 250)
                                .foregroundStyle(Color.gray.opacity(0.3))
                                .overlay {
                                    ProgressView()
                                        .tint(.white)
                                }
                            
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 100)
                .padding(.top)
            }
        } else {
            RoundedRectangle(cornerRadius: 16)
                .foregroundStyle(.historyEmptyRectFG)
                .overlay {
                    VStack(spacing: 0) {
                        Image(.historyStars)
                            .padding(.bottom, 40)
                        
                        Text("It's empty now")
                            .font(.inTight(size: 22, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.bottom, 24)
                        
                        Button {

                        } label: {
                            Text("Generate")
                                .font(.inTight(size: 16, weight: .medium))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(Color.buttonFG)
                                .clipShape(RoundedRectangle(cornerRadius: 24))
                                .padding(.horizontal, 22)
                        }

                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 100)
                .padding(.top)
        }
        
    }
}

#Preview {
    MainView()
}
