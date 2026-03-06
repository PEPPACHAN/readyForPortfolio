






import SwiftUI

struct Paywall: View {
    @AppStorage("isFirstAppear") private var isFirstAppear = true
    private let screen = UIScreen.main.bounds
    private let benefitesArr = ["Full access to editing", "Infinite AI tattoo generator", "Unlimited image upload"]
    
    @StateObject private var purchaseManager = PurchaseManager.shared
    @Binding var isPaywall: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            Text("TAttoo.AI")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.white)
                .padding(10)
                .background(Color.black)
                .cornerRadius(15)
                .padding(.bottom, 17)
            
            Text("Upgrade to PRO")
                .font(.system(size: 20))
                .foregroundStyle(.white)
                .padding(.bottom, 30)
            
            VStack(alignment: .leading, spacing: 12) {
                ForEach(benefitesArr, id: \.self) { item in
                    HStack(spacing: 23) {
                        Image("star")
                        Text(item)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 13)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(red: 0.53, green: 0.46, blue: 0.88).opacity(0.27))
                    .cornerRadius(23)
                    .padding(.horizontal, 55)
                }
            }
            .padding(.bottom, 40)
            
            VStack(spacing: 12) {
                ForEach(purchaseManager.products, id: \.id) { product in
                    RoundedRectangle(cornerRadius: 20)
                        .foregroundStyle( purchaseManager.choice == product ? .white :
                            Color(red: 0.09, green: 0.09, blue: 0.1)
                        )
                        .frame(height: 61)
                        .overlay {
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(lineWidth: purchaseManager.choice == product ? 3: 1)
                                .foregroundStyle(
                                    purchaseManager.choice == product ?
                                    Color(red: 0.55, green: 0.3, blue: 0.98): .white
                                )
                        }
                        .overlay {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Weekly")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(purchaseManager.choice == product ? .black: .white)
                                    
                                    if purchaseManager.products.first == product {
                                        Text("3 day free")
                                            .font(.system(size: 12))
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 8)
                                            .background(Color(red: 0.55, green: 0.3, blue: 0.98))
                                            .cornerRadius(40)
                                    } else if purchaseManager.products.last == product {
                                        Text("Just \(product.displayPrice) per year")
                                            .font(.system(size: 12))
                                            .foregroundStyle(purchaseManager.choice == product ? .black: .white)
                                    } else {
                                        Text("Just \(product.displayPrice) per month")
                                            .font(.system(size: 12))
                                            .foregroundStyle(purchaseManager.choice == product ? .black: .white)
                                    }
                                    
                                }
                                
                                Spacer()
                                
                                VStack {
                                    Text(product.displayPrice)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(purchaseManager.choice == product ? .black: .white)
                                    
                                    if purchaseManager.products.first == product {
                                        Text("per week")
                                            .font(.system(size: 12))
                                            .foregroundStyle(purchaseManager.choice == product ? .black: .white)
                                    } else if purchaseManager.products.last == product {
                                        Text("per year")
                                            .font(.system(size: 12))
                                            .foregroundStyle(purchaseManager.choice == product ? .black: .white)
                                    } else {
                                        Text("per mon")
                                            .font(.system(size: 12))
                                            .foregroundStyle(purchaseManager.choice == product ? .black: .white)
                                    }
                                }
                                .frame(width: 60, alignment: .leading)
                                
                            }
                            .padding(.horizontal, 20)
                        }
                        .overlay(alignment: .topTrailing) {
                            if purchaseManager.products.first == product {
                                Text("Popular")
                                    .padding(.vertical, 4)
                                    .padding(.horizontal, 16)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(purchaseManager.choice == product ? .white: .black)
                                    .background( purchaseManager.choice == product ?
                                                 Color(red: 0.55, green: 0.3, blue: 0.98): .white
                                    )
                                    .cornerRadius(49)
                                    .offset(x: -65, y: -13)
                            }
                            
                        }
                        .padding(.horizontal, 30)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)){
                                purchaseManager.choice = product
                            }
                        }
                    
                }
            }
            .padding(.bottom, 8)
            
            HStack(spacing: 8) {
                Image("Shield")
                Text("Cancel anytime")
                    .font(.system(size: 14))
                    .foregroundStyle(.white)
            }
            
            Spacer()
            
            Text("Continue")
                .font(.system(size: 16, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .center)
                .frame(height: screen.height/14.56)
                .foregroundStyle(.white)
                .background(Color(red: 0.55, green: 0.3, blue: 0.98))
                .cornerRadius(49)
                .padding(.horizontal)
                .padding(.bottom, 20)
                .onTapGesture {
                    Task {
                        if let prod = purchaseManager.choice {
                            do {
                                try await purchaseManager.purchase(prod)
                            } catch {
                                print(error.localizedDescription)
                            }
                        }
                    }
                }
            
            HStack {
                Spacer()
                
                Text("Privacy")
                Spacer()
                
                Text("Restore purchase")
                    .onTapGesture {
                        purchaseManager.restore()
                    }
                Spacer()
                
                Text("Terms")
                Spacer()
                
            }
            .frame(maxWidth: .infinity)
            .font(.system(size: 12))
            .foregroundStyle(.white)
            .padding(.bottom, 40)
            
        }
        .frame(width: screen.width, height: screen.height)
        .overlay(alignment: .topTrailing, content: {
            Image("xmark")
                .padding(.trailing, 17)
                .padding(.top, screen.height == 667 ? 10: 56)
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isFirstAppear = false
                        isPaywall = false
                    }
                }
        })
        .background(
            Image("Paywall")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: screen.width, height: screen.height+5)
                .ignoresSafeArea()
        )
    }
}

#Preview {
    Onboard()
}
