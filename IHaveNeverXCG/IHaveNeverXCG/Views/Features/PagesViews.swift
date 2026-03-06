






import SwiftUI
import StoreKit
import ApphudSDK

struct FirstPageView: View {
    @AppStorage("language") private var language = ""
    private let screen = UIScreen.main.bounds
    var body: some View {
        ZStack{
            VStack{
                Image("firstPageFirst")
                Image("firstPageOther")
            }
            .offset(y: -50)
            .mask({
                Rectangle()
                    .offset(y: -250)
                    .blur(radius: 50)
                    .frame(width: 1000, height: 700)
            })
            VStack(spacing: hasRoundedCorners() ? 20: 7){
                Text("1MQuestions".changeLocale(lang: language))
                    .multilineTextAlignment(.center)
                    .font(.custom("inter", size: 26.94))
                    .fontWeight(.bold)
                    .frame(maxWidth: screen.width/1.72, maxHeight: screen.height/12.9)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(Color.white)
                Text("haveFun".changeLocale(lang: language))
                    .multilineTextAlignment(.center)
                    .font(.custom("inter", size: 20.5))
                    .frame(maxWidth: screen.width/1.57, maxHeight: screen.height/17.04)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(Color.white)
            }
            .offset(y: hasRoundedCorners() ? 210: 190)
        }
    }
}

struct SecondPageView: View {
    @AppStorage("language") private var language = ""
    private let screen = UIScreen.main.bounds
    var body: some View {
        ZStack{
            Image("handKeeper")
                .offset(y: -100)
            VStack(spacing: hasRoundedCorners() ? 20: 7){
                Text("sexDirtyQuestions".changeLocale(lang: language))
                    .multilineTextAlignment(.center)
                    .font(.custom("inter", size: 26.94))
                    .fontWeight(.bold)
                    .foregroundStyle(Color.white)
                Text("lotsOfDirty".changeLocale(lang: language))
                    .multilineTextAlignment(.center)
                    .font(.custom("inter", size: 20.5))
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(Color.white)
            }
            .offset(y: hasRoundedCorners() ? 210: 180)
        }
    }
}

struct ThirdPageView: View {
    @AppStorage("language") private var language = ""
    var body: some View {
        VStack(spacing: 20){
            Spacer()
            
            Image("logo")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 160, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 37))
                .offset(y: -25)
                .padding(.bottom, 30)
            
            VStack(spacing: -18){
                Image(systemName: "star.fill")
                    .foregroundStyle(Color.yellow)
                    .font(.custom("inter", size: 25))
                HStack(spacing: 40){
                    ForEach(0..<2){ _ in
                        Image(systemName: "star.fill")
                            .foregroundStyle(Color.yellow)
                            .font(.custom("inter", size: 25))
                    }
                }
                HStack(spacing: 100){
                    ForEach(0..<2){ _ in
                        Image(systemName: "star.fill")
                            .foregroundStyle(Color.yellow)
                            .font(.custom("inter", size: 25))
                    }
                }
            }
            .padding(.bottom, 30)
            
            Text("thankYou".changeLocale(lang: language))
                .multilineTextAlignment(.center)
                .font(.custom("inter", size: 26.94))
                .fontWeight(.bold)
                .foregroundStyle(Color.white)
            Text("showYourLove".changeLocale(lang: language))
                .multilineTextAlignment(.center)
                .font(.custom("inter", size: 20.5))
                .foregroundStyle(Color.white)
        }
        .padding(.bottom, 50)
    }
}


struct FourthPageView: View {
    @EnvironmentObject var purchaseManager: PurchaseManager
    @AppStorage("language") private var language = ""
    
    var body: some View {
        VStack(spacing: 30){
            if purchaseManager.isPurchasedShow{
                HStack{
                    Spacer()
                    Image(systemName: "xmark")
                        .foregroundStyle(Color.gray.opacity(0.5))
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.5)){
                                purchaseManager.isPurchasedShow = false
                                purchaseManager.paywallClose()
                            }
                        }
                }
                .offset(y: hasRoundedCorners() ? -30: 20)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 50)
                .padding(.top, 40)
            }
            Image("logo")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 78.5, height: 78.5)
                .clipShape(RoundedRectangle(cornerRadius: 18.4))
                .offset(y: hasRoundedCorners() ? -60: -10)
            
            Text("getFullAccess".changeLocale(lang: language))
                .font(.custom("inter", size: 26.94))
                .fontWeight(.bold)
                .foregroundStyle(Color.white)
                .offset(y: hasRoundedCorners() ? -40: -10)
            
            VStack(alignment: .leading, spacing: 20){
                HStack{
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.white)
                    HStack(spacing: 5){
                        Text("AICards".changeLocale(lang: language))
                            .frame(width: 80, height: 25)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 50))
                            .font(.custom("inter", size: 16.6))
                            .foregroundStyle(Color.black)
                        Text("create".changeLocale(lang: language))
                            .font(.custom("inter", size: 16.6))
                            .foregroundStyle(Color.white)
                    }
                }
                HStack{
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.white)
                    
                    Text("3-DayFree".changeLocale(lang: language))
                        .font(.custom("inter", size: 16.6))
                        .foregroundStyle(Color.white)
                }
                HStack{
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.white)
                    Text("dirtySexCards".changeLocale(lang: language))
                        .font(.custom("inter", size: 16.6))
                        .foregroundStyle(Color.white)
                }
                HStack{
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.white)
                    Text("newContent".changeLocale(lang: language))
                        .font(.custom("inter", size: 16.6))
                        .foregroundStyle(Color.white)
                }
            }
            .offset(y: hasRoundedCorners() ? -40: -10)
            
            
                VStack(spacing: 10) {
                    ForEach(purchaseManager.products, id: \.productId) { prod in
                        HStack(spacing: 15){
                            VStack(alignment: .leading){
                                if let periodTitle = prod.skProduct?.subscriptionPeriod?.unit.periodTitleLocalized(lang: language) {
                                    Text(periodTitle)
                                        .foregroundStyle(Color.white)
                                        .font(.custom("inter", size: 16))
                                        .fontWeight(.bold)
                                }
                                HStack(spacing: 5){
                                    if let period = prod.skProduct?.introductoryPrice?.localizedSubscriptionPeriod{
                                        if let price = prod.skProduct?.localizedPrice {
                                            if let per = prod.skProduct?.subscriptionPeriod?.unit.periodsubTitleLocalized() {
                                                Text("3-DayFreeTrial".changeLocale(lang: language)+"\(price)"+"\(per))")
                                            }
                                        }
                                    } else {
                                        if let price = prod.skProduct?.localizedPrice {
                                            if let per = prod.skProduct?.subscriptionPeriod?.unit.periodsubTitleLocalized() {
                                                Text(price+per)
                                            }
                                        }
                                    }
                                }
                                .font(.custom("inter", size: 13.98))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .foregroundStyle(Color.white)
                                .fontWeight(.medium)
                            }
                            .padding(.leading, 25)
                            Spacer()
                            if purchaseManager.choice == prod {
                                Image("circleActive")
                                    .overlay(alignment: .center) {
                                        Image("ring")
                                    }
                                    .padding(.trailing, 25)
                            } else {
                                Image("circleDiactive")
                                    .padding(.trailing, 25)
                            }
                        }
                        .frame(width: 370, height: 60)
                        .background(Color(red: 79/255, green: 55/255, blue: 147/255))
                        .clipShape(RoundedRectangle(cornerRadius: 100))
                        .overlay {
                            RoundedRectangle(cornerRadius: 100)
                                .stroke(Color.white, lineWidth: purchaseManager.choice == prod ? 1: 0)
                        }
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)){
                                purchaseManager.choice = prod
                            }
                        }
                    }
                }
                .padding(purchaseManager.isPurchasedShow ? hasRoundedCorners() ? 20: 0: 0)
                .padding(.bottom, hasRoundedCorners() ? 0: -20)
                .offset(y: hasRoundedCorners() ? 0: -10)
            
            if purchaseManager.isPurchasedShow{

                VStack{
                    Button (action: {
                        GameInfo.shared.selectedIndex = []
                        GameInfo.shared.categoryName = []
                        GameInfo.shared.categoryNameEn = []
                        GameInfo.shared.gameData = []
                        GameInfo.shared.indexArray = []
                        purchaseManager.purchase()
                    }){
                        Text("continue".changeLocale(lang: language))
                            .font(.custom("inter", size: 16))
                            .fontWeight(.bold)
                            .foregroundStyle(Color.black)
                            .frame(maxWidth: UIScreen.main.bounds.width - 100)
                            .frame(height: 60)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 100))
                    }
                    .offset(y: hasRoundedCorners() ? -10: -38)
                    
                    HStack {
                        Button(action: {
                            if let url = URL(string: "Terms") {
                                UIApplication.shared.open(url)
                            }
                        }, label: {
                            Text("Terms of Use")
                        })
                        Spacer()
                        Button {
                            purchaseManager.restore()
                        } label: {
                            Text("Restore")
                        }
                        Spacer()
                        Button(action: {
                            if let url = URL(string: "/Privacy-Policy") {
                                UIApplication.shared.open(url)
                            }
                        }, label: {
                            Text("Privacy Policy")
                        })
                    }
                    .foregroundStyle(Color.gray.opacity(0.4))
                    .font(.custom("inter", size: 14.09))
                    .fontWeight(.medium)
                    .offset(y: hasRoundedCorners() ? 30: 2)
                    .padding(.horizontal, 50)
                }
                .padding(.bottom)
            }
        }
    }
}

#Preview {
    FirstFeaturesPageView()
}
