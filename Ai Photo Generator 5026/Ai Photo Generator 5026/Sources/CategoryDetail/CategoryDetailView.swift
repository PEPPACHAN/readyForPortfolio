






import SwiftUI
import Kingfisher

struct CategoryDetailView: View {
    @EnvironmentObject private var page: PagesManager
    
    
    var body: some View {
        if let category = page.selectedCategory {
            VStack(spacing: 0) {
                Text(category.title ?? "No title")
                    .font(.inTight(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .leading) {
                        Image(.return)
                            .onTapGesture {
                                page.currentPage = .main
                            }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .padding(.bottom)
                
                
                ScrollView(showsIndicators: false) {
                    let columns = [
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8)
                    ]
                    
                    LazyVGrid(columns: columns) {
                        ForEach(category.effects, id: \.id) { item in
                            img(item.previewProduction)
                                .overlay(alignment: .bottomLeading) {
                                    Text(item.title ?? "")
                                        .font(.inTight(size: 16, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .shadow(color: .black, radius: 2)
                                        .padding(12)
                                }
                        }
                    }
                }
            }
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    @ViewBuilder
    func img(_ string: String) -> some View {
        if let url = URL(string: string) {
            KFImage(url)
                .placeholder {
                    Rectangle()
                        .fill(Color.historyEmptyRectFG)
                        .frame(height: 240)
                        .overlay {
                            ProgressView()
                        }
                }
                .fade(duration: 0.2)
                .resizable()
                .frame(height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 16))
        } else {
            Rectangle()
                .fill(Color.historyEmptyRectFG.opacity(0.3))
                .frame(height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay {
                    Image(systemName: "xmark.circle.fill")
                }
        }
    }
}

#Preview {
    CategoryDetailView()
}
