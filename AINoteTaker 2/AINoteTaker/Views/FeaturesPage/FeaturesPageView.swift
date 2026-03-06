






import SwiftUI

struct FeaturesPageView: View {

    @StateObject private var purchaseManager = PurchaseManager.shared
    @StateObject private var appProperties = AppProperties.shared
    @AppStorage("isFirstAppear") private var isFirstAppear = true
    @AppStorage("language") private var language = "en"
    @State private var currentPage = 0
    private let appColorAccent = LinearGradient(
        stops: [
            Gradient.Stop(color: Color(red: 0.53, green: 0.53, blue: 1), location: 0.00),
            Gradient.Stop(color: Color(red: 0.44, green: 0.44, blue: 0.96), location: 0.25),
            Gradient.Stop(color: Color(red: 0.35, green: 0.35, blue: 0.92), location: 0.50),
            Gradient.Stop(color: Color(red: 0.26, green: 0.26, blue: 0.88), location: 0.75),
            Gradient.Stop(color: Color(red: 0.17, green: 0.17, blue: 0.85), location: 1.00),
        ],
        startPoint: UnitPoint(x: 0, y: 0.5),
        endPoint: UnitPoint(x: 1, y: 0.5)
    )
    
    private let imageArray = ["firstPage", "secondPage", "thirdPage", "fourthPage", ""]
    private let textArray = ["FirstPage", "SecondPage", "ThirdPage", "FourthPage", ""]
    
    var body: some View {
        ZStack{
            ZStack {

                Image("appTitle")
                

                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(Color.white)
                    .font(.system(size: 22))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 30)
                    .offset(y: -20)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.3)){
                            isFirstAppear = false
                            purchaseManager.isPurchasedShow = false
                        }
                    }
            }
            .offset(y: -350)
            

            if !purchaseManager.isPurchasedShow {

                HStack {
                    ForEach(0..<5) { index in
                        Rectangle()
                            .foregroundStyle(index == currentPage ? .white : .gray.opacity(0.5))
                            .frame(width: 60, height: 4)
                            .clipShape(.capsule)
                            .animation(.easeInOut, value: currentPage)
                    }
                }
                .offset(y: -310)
            }
            
            if currentPage < 4 {

                TabView(selection: $currentPage) {
                    ForEach(0..<5) { index in
                        VStack(spacing: 20) {
                            Image(imageArray[index])
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(maxWidth: .infinity, maxHeight: 300)
                                .offset(y:
                                            index == 0 ? 0:
                                            index == 1 ? 40:
                                            index == 2 ? 5:
                                            index == 3 ? 45:
                                            0
                                )
                        }
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .padding(.bottom, -100)
            } else {
                ProductsPageView()
            }
            
            RoundedRectangle(cornerRadius: 38)
                .frame(height: currentPage != 4 ? 264: 132)
                .foregroundStyle(Color.white)
                .overlay {
                    VStack {
                        Text(textArray[currentPage].changeLocale(lang: language))
                            .font(.system(size: 24, weight: .semibold))
                            .multilineTextAlignment(.center)
                            .padding(.top, 50)
                        Spacer()
                        Button {
                            if !appProperties.isBuying {
                                if currentPage < 4 {
                                    withAnimation(.bouncy(duration: 0.5)) {
                                        currentPage += 1
                                    }
                                } else {

                                    withAnimation(.bouncy(duration: 0.5)) {
                                        appProperties.isBuying = true
                                    }
                                }
                            } else {
                                Task{
                                    do{
                                        try await purchaseManager.purchase()
                                    }catch{
                                        print(error.localizedDescription)
                                    }
                                }
                            }
                        } label: {
                            Text(currentPage != 4 ?
                                 "Next".changeLocale(lang: language):
                                    "Try it for free".changeLocale(lang: language))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    appColorAccent
                                )
                                .cornerRadius(10)
                                .padding(.bottom, 40)
                        }
                    }
                    .padding(.horizontal, 42)
                }
                .offset(y: currentPage != 4 ? 300: 360)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background (
            appColorAccent, ignoresSafeAreaEdges: .all
        )
    }
}


#Preview {
    FeaturesPageView()
}
