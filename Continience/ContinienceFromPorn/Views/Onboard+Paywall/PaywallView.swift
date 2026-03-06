






import SwiftUI
import ApphudSDK

struct PaywallView: View {
    @StateObject private var purchaseManager = PurchaseManager.shared
    @AppStorage("paywall") private var isPaywall = false
    @AppStorage("mainPage") private var isMainPage = true
    
    let colors = AppColors()
    let screen = UIScreen.main.bounds
    let benefits = ["Personal Awards", "Medals For Progress", "Touch All Girls"]
    
    var body: some View {
        VStack {
            VStack(spacing: 0) {
                Spacer()
                
                HStack {
                    Spacer()
                    Text("Get Premium".changeLocale(lang: .lang))
                        .font(.custom("ActayWide-Bold", size: 25))
                        .foregroundStyle(.white)
                        .frame(width: .infinity)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .overlay(alignment: .trailing) {
                            Image(systemName: "xmark")
                                .foregroundStyle(.white.opacity(0.24))
                                .onTapGesture {
                                    purchaseManager.closePaywall()
                                }
                        }
                    Spacer()
                }
                .padding(.top, hasRoundedCorners() ? 16: 0)
                
                Spacer()
                
                if hasRoundedCorners() {
                    ZStack {
                        Image("PaywallLogo1")
                        Image("PaywallLogo2")
                            .offset(x: 63)
                        Image("PaywallLogo3")
                            .offset(x: 63*2)
                    }
                    .padding(.top, 40.87)
                    .offset(x: -screen.width/6.7)
                } else {
                    ZStack {
                        Image("PaywallLogo1")
                            .resizable()
                            .frame(width: 110, height: 80)
                        Image("PaywallLogo2")
                            .resizable()
                            .frame(width: 110, height: 80)
                            .offset(x: 43)
                        Image("PaywallLogo3")
                            .resizable()
                            .frame(width: 110, height: 80)
                            .offset(x: 43*2)
                    }
                    .padding(.top, 10.87)
                    .offset(x: -screen.width/7.7)
                }
                
                VStack(alignment: .leading, spacing: hasRoundedCorners() ? 17: 8) {
                    ForEach(benefits, id: \.self) { item in
                        HStack(spacing: 16) {
                            if !hasRoundedCorners() {
                                Image("checkMark")
                                    .resizable()
                                    .frame(width: 25, height: 25)
                            } else {
                                Image("checkMark")
                            }
                            
                            Text(item.changeLocale(lang: .lang))
                                .font(.custom("Kolobov Lineyka", size: 17.98))
                                .frame(width: .infinity, alignment: .leading)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            
                        }
                        .foregroundStyle(.white)
                    }
                }
                .padding(.top, hasRoundedCorners() ? 43.67: 10.67)
                

                ForEach(purchaseManager.products, id: \.vendorProductId) { prod in
                    if let skp = prod.sk2Product {
                        RoundedRectangle(cornerRadius: 26)
                            .foregroundStyle(prod.sk2Product == purchaseManager.choice?.sk2Product ? AnyShapeStyle(colors.accentGradient): AnyShapeStyle(colors.circleBG))
                            .frame(height: 84)
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.2)){
                                    purchaseManager.choice = prod
                                }
                            }
                            .overlay {
                                HStack {
                                    VStack(alignment: .leading, spacing: 5) {
                                        
                                        Text(skp.title.changeLocale(lang: .lang))
                                        .font(.custom("Kolobov Lineyka", size: 17.19))
                                        .foregroundStyle(.white.opacity(0.41))
                                        .frame(width: 100, alignment: .leading)
                                        
                                        HStack(spacing: 4) {
                                            Text(skp.displayPrice)
                                            Text(skp.period.changeLocale(lang: .lang))
                                                .font(.custom("Kolobov Lineyka", size: 13.06))
                                                .foregroundStyle(.white.opacity(0.41))
                                        }
                                        .font(.custom("ActayWide-Bold", size: 20))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                        .aspectRatio(contentMode: .fill)
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(spacing: 0) {
                                        HStack(spacing: 4) {
                                            Text(skp.rightPrice)
                                        }
                                        .font(.custom("ActayWide-Bold", size: 23.85))
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: 110)
                                        .aspectRatio(contentMode: .fill)
                                        .minimumScaleFactor(0.8)
                                        .lineLimit(1)
                                        .padding(.leading)
                                        
                                        Text(skp.periodLess.changeLocale(lang: .lang))
                                            .font(.custom("Kolobov Lineyka", size: 13.06))
                                            .foregroundStyle(.white.opacity(0.41))
                                    }
                                }
                                .overlay(alignment: .center) {
                                    if skp.type == "YEARLY" {
                                        
                                        HStack(spacing: 2) {
                                            Image("fire")
                                                .frame(width: 27, height: 27)
                                                .background(Color.white.opacity(0.15))
                                                .clipShape(Circle())
                                            Text("85% SALE".changeLocale(lang: .lang))
                                                .font(.custom("Kolobov Lineyka", size: 9.5))
                                                .foregroundStyle(.white)
                                                .lineSpacing(0.82)
                                                .frame(width: .infinity)
                                                .frame(maxWidth: 60)
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.7)
                                                .aspectRatio(contentMode: .fill)
                                                .padding(.trailing, 6.13)
                                        }
                                        .padding(1.37)
                                        .minimumScaleFactor(0.7)
                                        .background(colors.saleBG)
                                        .clipShape(Capsule())
                                        .offset(x: -10, y: -13)
                                        
                                    }
                                }
                                .padding(.leading, 22)
                                
                            }
                            .padding(.top, prod.sk2Product == purchaseManager.products.first?.sk2Product ? 44: 11)
                        
                    }
                }
                
                Button {
                    purchaseManager.purchase()
                } label: {
                    Text("Upgrade Plan".changeLocale(lang: .lang))
                        .font(.custom("Kolobov Lineyka", size: 16))
                        .foregroundStyle(.black)
                        .frame(width: .infinity)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white)
                        .cornerRadius(100)
                        .padding(.horizontal, 1)
                        .padding(.top, 27)
                        .padding(.bottom, 27)
                }
                
                Spacer()
                
                HStack {
                    Button {
                        purchaseManager.restore()
                    } label: {
                        Text("Restore".changeLocale(lang: .lang))
                            .frame(width: 110)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    Spacer()
                    Button {
                        if let url = URL(string: "-3") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Text("Terms".changeLocale(lang: .lang))
                            .frame(width: 110)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }

                    Spacer()
                    Button {
                        if let url = URL(string: "") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Text("Privacy".changeLocale(lang: .lang))
                            .frame(width: 110)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
                .foregroundStyle(.white.opacity(0.27))
                .font(.custom("Kolobov Lineyka", size: 14.58))
                .padding(.horizontal, 29)
            }
            .padding(.horizontal, 17)
            .padding(.top, hasRoundedCorners() ? 0: 10)
            .padding(.bottom, hasRoundedCorners() ? 0: 20)
        }
        .frame(maxWidth: screen.width, maxHeight: screen.height)
        .background(colors.mainBGColor)
        .onAppear {
            isMainPage = false
            if purchaseManager.products.isEmpty {
                Task {
                    do {
                        try await purchaseManager.loadProducts(paywall: .paywall)
                    } catch {
                        print("no products")
                    }
                }
            }
        }
    }
}

#Preview {
    PaywallView()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors().mainBGColor)
}

