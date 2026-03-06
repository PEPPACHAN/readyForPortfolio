






import SwiftUI

struct ProductsPageView: View {
    @StateObject private var purchaseManager = PurchaseManager.shared
    @StateObject private var appProperties = AppProperties.shared
    
    @AppStorage("language") private var language = "en"
    @AppStorage("isFirstAppear") private var isFirstAppear = true
    
    private let paymentTabsArray = ["messageTab", "cardTab", "quizzeTab", "translateTab", "youtubeTab"]
    
    var body: some View {
        ZStack {
            if purchaseManager.isPurchasedShow {
                ZStack {

                    Image("appTitle")
                    

                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.white)
                        .font(.system(size: 22))
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 30)
                        .offset(y: -20)
                        .onTapGesture {
                            isFirstAppear = false
                            purchaseManager.isPurchasedShow = false
                        }
                }
                .offset(y: -350)
            }

            VStack(spacing: 0) {



                Text("UnlimitedAccess".changeLocale(lang: language))
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(appProperties.appColorAccent)
                    .padding(.vertical, 5)
                    .padding(.horizontal, 10)
                    .background(Color.white)
                    .cornerRadius(10)
                    .overlay(alignment: .bottom) {
                        Text("7DaysFree".changeLocale(lang: language))
                            .offset(y: 30)
                    }
                    .frame(maxHeight: .infinity)
                    .offset(y: !appProperties.isBuying ? -20: 25)
                
                if appProperties.showPayment != 0 {
                    if !appProperties.isBuying {
                        HStack {
                            VStack(spacing: 8) {
                                Text("ADVANTAGES".changeLocale(lang: language))
                                    .font(.system(size: 16, weight: .bold))
                                    .aspectRatio(contentMode: .fill)
                                    .padding(.bottom, 6)
                                ForEach(paymentTabsArray, id: \.self) { item in
                                    HStack {
                                        Image(item)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: 24, height: 24)
                                            .padding(.vertical, 11)
                                        Spacer()
                                        Text(item.changeLocale(lang: language))
                                            .font(.system(size: 12, weight: .bold))
                                            .multilineTextAlignment(.center)
                                        Spacer()
                                    }
                                    .foregroundStyle(.white)
                                    .frame(width: 144, height: 36, alignment: .leading)
                                    .padding(.horizontal, 12)
                                    .background(Color.white.opacity(0.3))
                                    .cornerRadius(14)
                                }
                            }
                            .frame(width: .infinity)
                            .padding(.trailing, 37)
                            VStack(spacing: 8) {
                                Text("BASIC".changeLocale(lang: language))
                                    .font(.system(size: 16, weight: .bold))
                                    .aspectRatio(contentMode: .fill)
                                    .padding(.bottom, 6)
                                ForEach(0..<paymentTabsArray.count, id: \.self) { index in
                                    Image(systemName: index == 0 ? "checkmark.circle.fill": "minus.circle")
                                        .font(.system(size: 24))
                                        .foregroundStyle(.white)
                                        .frame(width: 48, height: 36)
                                        .background(Color.white.opacity(0.3))
                                        .cornerRadius(14)
                                }
                            }
                            .padding(.trailing, 27)
                            VStack(spacing: 8) {
                                Text("UNLIMITED".changeLocale(lang: language))
                                    .font(.system(size: 16, weight: .bold))
                                    .aspectRatio(contentMode: .fill)
                                    .padding(.bottom, 6)
                                ForEach(paymentTabsArray, id: \.self) { item in
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 24))
                                        .frame(width: 48, height: 36)
                                        .background(Color.white.opacity(0.3))
                                        .cornerRadius(14)
                                }
                            }
                        }
                        .offset(y: -60)
                        .opacity(appProperties.isBuying ? 0: 1)
                    } else {
                        VStack {
                            VStack(spacing: 8) {
                                HStack(spacing: 8) {
                                    shortAdvTabs(0)
                                    shortAdvTabs(1)
                                }
                                HStack(spacing: 8) {
                                    shortAdvTabs(2)
                                    shortAdvTabs(3)
                                }
                                shortAdvTabs(4)
                            }
                            .offset(y: -60)
                            
                            RoundedRectangle(cornerRadius: 20)
                                .foregroundStyle(Color.white)
                                .opacity(purchaseManager.choice == 0 ? 1: 0.35)
                                .frame(maxWidth: .infinity)
                                .frame(height: 86)
                                .padding(.horizontal, 15)
                                .shadow(color: Color(red: 0.78, green: 0.75, blue: 0.75).opacity(0.4), radius: 13, x: 0, y: 1)
                                .overlay {
                                    HStack {
                                        Image(systemName: purchaseManager.choice == 0 ? "checkmark.circle.fill": "circle")
                                            .padding(.trailing, 8)
                                            .font(.system(size: 20))
                                            .foregroundStyle( purchaseManager.choice != 0 ? Color.white: Color.white, appProperties.appColorAccent)
                                        VStack(alignment: .leading, spacing: 10) {
                                            HStack{
                                                Text("YearlyPlan".changeLocale(lang: language))
                                                    .font(.system(size: 16, weight: .semibold))
                                                Spacer()
                                                Text("832,50 RUB/mon")
                                                    .font(.system(size: 16, weight: .semibold))
                                            }
                                            .foregroundStyle(purchaseManager.choice == 0 ? Color.black: Color.white)
                                            Text("1 year for 9 990.00 RUB")
                                                .font(.system(size: 12))
                                                .multilineTextAlignment(.center)
                                                .foregroundColor(purchaseManager.choice == 0 ? .black.opacity(0.44): .white.opacity(0.76))
                                        }
                                    }
                                    .padding(.vertical, 23)
                                    .padding(.horizontal, 31)
                                }
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        purchaseManager.choice = 0
                                    }
                                }
                            
                            RoundedRectangle(cornerRadius: 20)
                                .foregroundStyle(Color.white)
                                .opacity(purchaseManager.choice == 1 ? 1: 0.35)
                                .frame(maxWidth: .infinity)
                                .frame(height: 86)
                                .padding(.horizontal, 15)
                                .shadow(color: Color(red: 0.78, green: 0.75, blue: 0.75).opacity(0.4), radius: 13, x: 0, y: 1)
                                .overlay {
                                    HStack {
                                        Image(systemName: purchaseManager.choice == 1 ? "checkmark.circle.fill": "circle")
                                            .padding(.trailing, 8)
                                            .font(.system(size: 20))
                                            .foregroundStyle( purchaseManager.choice != 1 ? Color.white: Color.white, appProperties.appColorAccent
                                            )
                                        VStack(alignment: .leading, spacing: 10) {
                                            HStack{
                                                Text("MonthlyPlan".changeLocale(lang: language))
                                                    .font(.system(size: 16, weight: .semibold))
                                                Spacer()
                                                Text("447,50 RUB/week")
                                                    .font(.system(size: 16, weight: .semibold))
                                            }
                                            .foregroundStyle(purchaseManager.choice == 1 ? Color.black: Color.white)
                                            Text("1 month for 1 790.00 RUB")
                                                .font(.system(size: 12))
                                                .multilineTextAlignment(.center)
                                                .foregroundColor(purchaseManager.choice == 1 ? .black.opacity(0.44): .white.opacity(0.76))
                                        }
                                    }
                                    .padding(.vertical, 23)
                                    .padding(.horizontal, 31)
                                }
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        purchaseManager.choice = 1
                                    }
                                }
                            
                            RoundedRectangle(cornerRadius: 20)
                                .foregroundStyle(Color.white)
                                .opacity(purchaseManager.choice == 2 ? 1: 0.35)
                                .frame(maxWidth: .infinity)
                                .frame(height: 86)
                                .padding(.horizontal, 15)
                                .shadow(color: Color(red: 0.78, green: 0.75, blue: 0.75).opacity(0.4), radius: 13, x: 0, y: 1)
                                .overlay {
                                    HStack {
                                        Image(systemName: purchaseManager.choice == 2 ? "checkmark.circle.fill": "circle")
                                            .padding(.trailing, 8)
                                            .font(.system(size: 20))
                                            .foregroundStyle( purchaseManager.choice != 2 ? Color.white: Color.white, appProperties.appColorAccent
                                            )
                                        VStack(alignment: .leading, spacing: 10) {
                                            HStack{
                                                Text("WeeklyPlan".changeLocale(lang: language))
                                                    .font(.system(size: 16, weight: .semibold))
                                                Spacer()
                                                Text("128,4 RUB/day")
                                                    .font(.system(size: 16, weight: .semibold))
                                            }
                                            .foregroundStyle(purchaseManager.choice == 2 ? Color.black: Color.white)
                                            Text("1 week  for 899.00 RUB")
                                                .font(.system(size: 12))
                                                .multilineTextAlignment(.center)
                                                .foregroundColor(purchaseManager.choice == 2 ? .black.opacity(0.44): .white.opacity(0.76))
                                        }
                                    }
                                    .padding(.vertical, 23)
                                    .padding(.horizontal, 31)
                                }
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        purchaseManager.choice = 2
                                    }
                                }
                            
                        }
                        .offset(y: 80)
                        .opacity(appProperties.isBuying ? 1: 0)
                    }
                }
            }
            .foregroundStyle(Color.white)
            .padding(.bottom, 200)
            .onAppear{
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        appProperties.showPayment = 1
                    }
                }
            }
            
            if purchaseManager.isPurchasedShow {
                RoundedRectangle(cornerRadius: 38)
                    .frame(height: 132)
                    .foregroundStyle(Color.white)
                    .overlay {
                        VStack {
                            Text("")
                                .font(.system(size: 24, weight: .semibold))
                                .multilineTextAlignment(.center)
                                .padding(.top, 50)
                            Spacer()
                            Button {
                                if !appProperties.isBuying {

                                    withAnimation(.bouncy(duration: 0.5)) {
                                        appProperties.isBuying = true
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
                                Text("Try it for free".changeLocale(lang: language))
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(Color.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        appProperties.appColorAccent
                                    )
                                    .cornerRadius(10)
                                    .padding(.bottom, 40)
                            }
                        }
                        .padding(.horizontal, 42)
                    }
                    .offset(y: 360)
                
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                HStack(spacing: 0) {
                    Image("Back Icon")
                    Text("Back")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundStyle(.black)
            }
        }
        
    }
}

extension ProductsPageView {
    func shortAdvTabs(_ index: Int) -> some View {
        HStack(spacing: 10) {
            Image(paymentTabsArray[index])
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 24, height: 24)
                .padding(.vertical, 6)
            Text((paymentTabsArray[index]+(index<3 ? "" :"2")).changeLocale(lang: language))
                .font(.system(size: 16, weight: .semibold))
                .lineLimit(1)
                .aspectRatio(contentMode: .fill)
        }
        .padding(.horizontal, 12)
        .background(Color.white.opacity(0.3))
        .cornerRadius(14)
    }
}

#Preview {
    FeaturesPageView()
}
