






import SwiftUI

struct Onboard: View {
    @AppStorage("language") private var language = "en"
    @AppStorage("wasShown") var wasShown: Bool = false
    @State private var currentPage = 0
    @StateObject private var purchaseManager = PurchaseManager.shared
    
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        TabView(selection: $currentPage) {
            switch currentPage {
            case 0:
                FirstPage()
                    .tag(0)
                    .offset(y: -55)
                    .padding(.bottom, 68)
            case 1:
                SecondPage()
                    .tag(1)
                    .offset(y: -55)
                    .padding(.bottom, 68)
            case 2:
                ThirdPage()
                    .tag(2)
                    .offset(y: -55)
                    .padding(.bottom, 68)
            case 3:
                Paywall()
                    .tag(3)
                    .offset(y: -33)
            default:
                FirstPage()
                    .tag(0)
                    .offset(y: -55)
                    .padding(.bottom, 68)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
        .overlay(alignment: .bottom) {
            VStack {
                HStack {
                    ForEach(0..<4) { index in
                        Rectangle()
                            .foregroundStyle(
                                currentPage != 3 ?
                                index == currentPage ? Color(red: 56/255, green: 147/255, blue: 83/255) : Color(red: 247/255, green: 245/255, blue: 244/255) :
                                    index == currentPage ? Color(red: 234/255, green: 247/255, blue: 234/255) : Color(red: 65/255, green: 162/255, blue: 94/255)
                            )
                            .frame(width: 60, height: 4)
                            .clipShape(.capsule)
                            .animation(.easeInOut, value: currentPage)
                    }
                }
                .frame(maxWidth: screen.width, maxHeight: 4)
                .padding(.bottom, currentPage != 3 ? hasRoundedCorners() ? 23: 0: hasRoundedCorners() ? 80: 60)
                
                if currentPage < 3 {
                    Text("Get Started".changeLocale(lang: language))
                        .font(.custom("Geologica", size: 18))
                        .fontWeight(.bold)
                        .foregroundStyle(
                            Color(red: 234/255, green: 247/255, blue: 234/255)
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 62)
                        .background(
                            Color(red: 56/255, green: 147/255, blue: 83/255)
                        )
                        .cornerRadius(27)
                        .padding(.horizontal, 34)
                        .onTapGesture {
                            if currentPage < 3 {
                                withAnimation(.easeInOut(duration: 0.5)){
                                    currentPage+=1
                                }
                            } 
                        }
                }
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    currentPage = 3
                } label: {
                    if currentPage < 3 {
                        Text("Skip".changeLocale(lang: language))
                            .font(.custom("Geologica", size: 14))
                            .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                    }
                }
                
            }
        }
    }
}

#Preview {
    OnboardFirstPage()
}
