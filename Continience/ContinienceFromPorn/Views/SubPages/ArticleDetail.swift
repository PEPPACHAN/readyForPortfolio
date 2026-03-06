






import SwiftUI

struct ArticleDetail: View {
    
    @Environment(\.presentationMode) var presentationMode
    let colors = AppColors()
    let screen = UIScreen.main.bounds
    
    var index: Int
    @StateObject private var appProperties = AppProperties.shared
    
    var body: some View {
        VStack(alignment: .leading) {
            ScrollView {
                Image(appProperties.articleImages[index])
                    .cornerRadius(25)
                    .padding(.bottom, 28)
                
                Text(appProperties.articleTitles[index].changeLocale(lang: .lang))
                    .font(.custom("ActayWide-bold", size: 15.52))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 28)
                
                Text(appProperties.articleBody[index].changeLocale(lang: .lang))
                    .font(.custom("Kolobov Lineyka", size: 13))
                    .foregroundStyle(.white)
                    .padding(.bottom, 36)
                
            }
        }
        .padding(.top, hasRoundedCorners() ? 10: 20)
        .frame(maxWidth: screen.width, maxHeight: screen.height, alignment: .leading)
        .padding(.horizontal, 18)
        .background(colors.mainBGColor)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Circle()
                        .frame(width: 43)
                        .foregroundStyle(colors.checkmarkCircleBG)
                        .overlay {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white)
                        }
                }
            }
        }
        
    }
}




