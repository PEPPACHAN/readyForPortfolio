






import SwiftUI

struct Articles: View {
    
    @Environment(\.presentationMode) var presentationMode
    
    let colors = AppColors()
    let screen = UIScreen.main.bounds
    @AppStorage("awardsArray") private var awardsArr: Int = -1
    @AppStorage("recordStreak") private var recordStreak: Double = 0
    @AppStorage("unlockedArticles") private var unlockedArticles: Int = 0
    @StateObject private var appProperties = AppProperties.shared
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25)
                .frame(height: 200)
                .foregroundStyle(colors.circleBG)
                .offset(y: hasRoundedCorners() ? -screen.height/1.9: -screen.height/1.7)
            
            ScrollView {
                
                if unlockedArticles == 0 {
                    VStack {
                        Text("Complete tasks on the Progress page to unlock more articles".changeLocale(lang: .lang))
                            .font(.custom("Kolobov Lineyka", size: 16))
                            .foregroundStyle(.white.opacity(0.66))
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    
                }
                
                ForEach(0..<(unlockedArticles<10 ? unlockedArticles: appProperties.articleImages.count)) { index in
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Image(appProperties.articleImages[index])
                            .cornerRadius(25)
                            .padding(.bottom, 15)
                        Text(appProperties.articleTitles[index].changeLocale(lang: .lang))
                            .font(.custom("ActayWide-bold", size: 15.52))
                            .padding(.bottom, 17)
                        
                        HStack {
                            
                            NavigationLink {
                                ArticleDetail(index: index)
                            } label: {
                                Text("Read".changeLocale(lang: .lang))
                                    .font(.custom("Kolobov Lineyka", size: 16))
                                    .padding(.horizontal, 44)
                                    .padding(.vertical, 14)
                                    .background(colors.accentColor)
                                    .cornerRadius(100)
                            }
                            
                            Text(appProperties.articleReadingTime[index].changeLocale(lang: .lang))
                                .font(.custom("Kolobov Lineyka", size: 15))
                                .opacity(0.41)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                    }
                    .padding(.bottom, 21)
                    .padding(.horizontal, 17)
                    
                }
            }
            .foregroundStyle(.white)
            .padding(.top, hasRoundedCorners() ? 0: 20)
        }
        .frame(maxWidth: screen.width, maxHeight: screen.height)

        .preferredColorScheme(.dark)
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
            
            ToolbarItem(placement: .principal) {
                Text("Articles".changeLocale(lang: .lang))
                    .font(.custom("ActayWide-bold", size: 20))
                    .foregroundStyle(.white)
            }
            
        }
    }
}

#Preview {
    Articles()
}
