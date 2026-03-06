






import SwiftUI
import StoreKit
import Adapty

struct OnboardView: View {
    @AppStorage("onboard") private var isOnboardShowen = false
    @AppStorage("paywall") private var isPaywall = false
    let colors = AppColors()
    let titles = ["Start a new life", "Collect everything", "Always visit"]
    let bodyText = ["choose different beautiful girls to suit your taste", "Touch and get the best rchevki and rewards", "Just come in every day and get achievements"]
    
    @State private var currentPage = 0
    let screen = UIScreen.main.bounds
    
    var body: some View {
        VStack{
            HStack {

                ForEach(0..<3) { index in
                    Rectangle()
                        .foregroundStyle(index == currentPage ? colors.accentColor : colors.mainObjectBG)
                        .frame(width: 41, height: 4)
                        .clipShape(.capsule)
                        .animation(.easeInOut, value: currentPage)
                }
            }
            .frame(maxWidth: screen.width)
            .overlay(alignment: .trailing) {
                Button {
                    withAnimation(.easeInOut(duration: 0.5)){
                        isOnboardShowen = true
                        isPaywall = true
                    }
                } label: {
                    Text("Skip".changeLocale(lang: .lang))
                        .foregroundStyle(colors.bodyTextColor)
                        .font(.custom("Kolobov Lineyka", size: 16))

                        .padding(.trailing, 24)
                        .frame(width: .infinity)
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)

                }
            }
            .padding(.horizontal, 50)
            .padding(.top, 40)
            
            ZStack {
                TabView(selection: $currentPage) {
                    FirstPageView()
                        .tag(0)
                    SecondPageView()
                        .tag(1)
                    ThirdPageView()
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                Circle()
                    .foregroundStyle(colors.circleBG)
                    .frame(width: 811, height: 658)
                    .offset(y: hasRoundedCorners() ? 440: 400)
                    .shadow(color: colors.accentColor, radius: 4, y: -4)
                
                VStack(spacing: 15) {
                    Text(titles[currentPage].changeLocale(lang: .lang))
                        .foregroundStyle(Color.white)
                        .font(.custom("ActayWide-bold", size: 32))
                        .frame(maxWidth: .infinity)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    
                    Text(bodyText[currentPage].changeLocale(lang: .lang))
                        .foregroundStyle(colors.bodyTextColor)
                        .font(.custom("Kolobov Lineyka", size: 16))
                        .frame(maxWidth: .infinity)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                    
                }
                .frame(width: screen.width/1.244)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 38.17)
                .offset(y: hasRoundedCorners() ? 220: 170)
                
                Text(currentPage != 2 ? "Continue".changeLocale(lang: .lang): "Start now".changeLocale(lang: .lang))
                    .font(.custom("Kolobov Lineyka", size: 16))
                    .fontWeight(.regular)
                    .foregroundStyle(Color.black)
                    .frame(maxWidth: screen.width/1.65, maxHeight: screen.height/15.21)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 100))
                    .offset(y: hasRoundedCorners() ? 330: 250)
                    .onTapGesture {
                        if currentPage == 0 {
                            withAnimation(.spring(duration: 0.5)){
                                currentPage+=1
                            }
                            
                        } else if currentPage == 1 {
                            requestReview()
                            withAnimation(.spring(duration: 0.5)){
                                currentPage+=1
                            }
                            
                        } else {
                            withAnimation(.spring(duration: 0.5)){
                                isOnboardShowen = true
                                isPaywall = true
                            }
                        }
                    }

            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colors.mainBGColor)
        .onAppear {
            Task {
                do {
                    try await PurchaseManager.shared.loadProducts(paywall: .onboard)
                } catch {
                    print("Cannot load onboard")
                }
            }
        }
    }
}

#Preview {
    OnboardView()
}

extension OnboardView {
    func requestReview() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
