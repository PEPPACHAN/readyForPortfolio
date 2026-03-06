






import SwiftUI

struct Paywall: View {
   
    @EnvironmentObject private var tabs: TabSettings
    @StateObject private var purchaseManager = PurchaseManager.shared
    @AppStorage("isOnboard") private var isOnboard = true
    
    private let possibilities = ["Scan and Identify any the object", "Access to AI chatbot", "Explore the world with your phone's camera"]
    private let possibilitiesIcons = ["Scanner", "ai-chat", "explore"]
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                Text("Premium".changeLocale())
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 20)
                    .background(Color.accent)
                    .cornerRadius(36)
                    .offset(y: .screen.height == CGFloat(667) ? -60: 0)
                    
                
                Spacer()
                    
                if tabs.state == .onboard {
                    Text("Skip".changeLocale())
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white.opacity(0.51))
                        .onTapGesture {
                            if isOnboard {
                                tabs.state = .tutorial
                            } else {
                                tabs.state = .home
                            }
                            isOnboard = false
                        }
                        .offset(y: .screen.height == CGFloat(667) ? -60: 0)
                        
                } else if tabs.state == .paywall {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white.opacity(0.51))
                        .onTapGesture {
                            tabs.state = .home
                            isOnboard = false
                        }
                        .offset(y: .screen.height == CGFloat(667) ? -60: 0)
                }
            }
            .frame(width: .screen.width/1.51)
            .frame(width: .screen.width, alignment: .trailing)
            .padding(.trailing, 15)
            
            Spacer()
            
            ForEach(0..<(CGFloat.screen.height == CGFloat(667) ? 2: 3)) { index in
                HStack(spacing: 13) {
                    Image(possibilitiesIcons[index])
                    Text(possibilities[index].changeLocale())
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                }
                .frame(width: .screen.width/1.45, alignment: .leading)
                .padding(.bottom, 15)
            }
            
            VStack(alignment: .leading, spacing: 10) {
                ForEach(purchaseManager.products, id: \.productId) { prod in
                    HStack(spacing: 0) {
                        Image(systemName: purchaseManager.choice == prod ? "checkmark.circle.fill": "circle")
                            .font(.system(size: 24))
                            .foregroundStyle(.white, .accent)
                            .padding(.trailing, 14)
                            .animation(.easeInOut(duration: 0.2), value: purchaseManager.choice)
                        
                        VStack(alignment: .leading, spacing: 6) {
                            if let periodTitle = prod.skProduct?.subscriptionPeriod?.unit.periodTitleLocalized() {
                                if let period = prod.skProduct?.introductoryPrice?.localizedSubscriptionPeriod{
                                    Text("\(periodTitle) \("(free 3 days)".changeLocale())")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(.white)
                                } else {
                                    Text("\(periodTitle)")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(.white)
                                }
                                
                                if let price = prod.skProduct?.localizedPrice {
                                    if let period = prod.skProduct?.subscriptionPeriod?.unit.getPeriodString() {
                                        Text("just ".changeLocale() + "\(price)" + (" per \(period)".changeLocale()))
                                            .font(.system(size: 14))
                                            .foregroundStyle(.white.opacity(0.7))
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 10)
                        
                        Spacer()
                        if purchaseManager.products.last == prod {
                            Text("Save 87%".changeLocale())
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.vertical, 4)
                                .padding(.horizontal, 8)
                                .background(Color.acRed)
                                .cornerRadius(29)
                        }
                    }
                    .frame(width: .screen.width-54, height: 64, alignment: .leading)
                    .padding(.horizontal, 18)
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(14)
                    .onTapGesture {
                        purchaseManager.choice = prod
                    }
                }
            }
            .padding(.top, 17)
            .padding(.bottom, 24)
            
            Button {
                Task {
                    do {
                        try await purchaseManager.purchase()
                        if isOnboard {
                            tabs.state = .tutorial
                        } else {
                            tabs.state = .home
                        }
                        isOnboard = false
                    } catch {
                        print("cant purchase")
                    }
                }
            } label: {
                Text("Continue".changeLocale())
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.black)
                    .padding(.vertical, 22)
                    .frame(width: .screen.width-70)
                    .background(Color.white)
                    .cornerRadius(94)
                    .padding(.bottom, tabs.state == .onboard ? 30: 0)
                    
                
            }
                
        }
        .frame(width: .screen.width, height: .screen.height-100)
        .frame(width: .screen.width, height: .screen.height)
        .offset(y: .screen.height == CGFloat(667) ? tabs.state == .paywall ? 40: 60: 0)
        .background(
            Image("paywall")
                .resizable()
                .ignoresSafeArea()
        )
        .onAppear{
            Task{
                do {
                    try await purchaseManager.loadProducts(paywall: tabs.state == .paywall ? .paywall: .onboard)
                } catch {
                    print(error.localizedDescription)
                }
            }
        }
    }
}

#Preview {
    Paywall()
}
