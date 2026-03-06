






import SwiftUI
import Kingfisher

struct EffectsView: View {
    
    @AppStorage("gender") private var gender = "m"
    @StateObject var vm: MainViewModel
    @EnvironmentObject private var page: PagesManager
    
    var body: some View {
        
        if vm.effectsItems != [] {
            ScrollView(showsIndicators: false) {
                ForEach(vm.effectsItems, id: \.id) { item in
                    if item.title != nil {
                        Button {
                            page.selectedCategory = item
                            page.currentPage = .categoryDetail
                        } label: {
                            HStack {
                                Text(item.title ?? "")
                                    .font(.inTight(size: 22, weight: .semibold))
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.inTight(size: 16, weight: .semibold))
                                
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal)
                            .padding(.top, vm.effectsItems.first == item ? 16: 24)
                            .padding(.bottom)
                            
                        }
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            let effectsCount = min(item.effects.filter { $0.gender == gender || $0.gender == nil }.count, 5)
                            HStack(spacing: 8) {
                                ForEach(0..<effectsCount, id: \.self) { index in
                                    showPreview(url: item.effects.filter { $0.gender == gender || $0.gender == nil }[index].previewProduction)
                                        .overlay(alignment: .bottomLeading, content: {
                                            Text(item.effects[index].title ?? "")
                                                .font(.inTight(size: 16, weight: .semibold))
                                                .foregroundStyle(.white)
                                                .shadow(color: .black, radius: 2)
                                                .padding(12)
                                        })
                                        .padding(.leading, index == 0 ? 16 : 0)
                                        .padding(.trailing, index == effectsCount - 1 ? 16 : 0)
                                        .padding(.bottom, vm.effectsItems.last == item ? 22: 0)
                                }
                            }
                        }
                        
                    }
                }
            }
            .padding(.bottom, 80)
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        
    }
    
    
    @ViewBuilder
    func showPreview(url: String?) -> some View {
        if let urlString = url, let imageUrl = URL(string: urlString) {
            KFImage(imageUrl)
                .fade(duration: 0.2)
                .resizable()
                .frame(width: 140, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            
        } else {
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 140, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
}




