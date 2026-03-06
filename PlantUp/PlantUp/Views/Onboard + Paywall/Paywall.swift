






import SwiftUI

struct Paywall: View {
    @AppStorage("showBottomBar") private var showBar = true
    @AppStorage("isFirstAppear") private var isFirstAppear = true
    @AppStorage("language") private var language = "en"
    @Environment(\.presentationMode) var presentationMode
    private let screen = UIScreen.main.bounds
    private let img = ["paywallPlant", "paywallBug", "paywallSun"]
    private let text = ["Study the plants around you - just\ntake a photo", "Find out what your indoor\nflower is missing", "Learn how to care for plants"]
    @StateObject private var purchaseManager = PurchaseManager.shared
    
    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                Image("PaywallObj")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: proxy.size.width/1.93)
                    .padding(.top, proxy.size.width/10)
                

                VStack(alignment: .leading, spacing: 14) {
                    ForEach(0..<3) { index in
                        HStack {
                            Image(img[index])
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: proxy.size.width/15.87)
                            
                            Text(text[index].changeLocale(lang: language))
                                .font(.custom("Geologica", size: proxy.size.width/26.92))
                                .fontWeight(.medium)
                                .foregroundStyle(.white)
                        }
                    }
                }
                .padding(.bottom, -proxy.size.width/12)
                .padding(.trailing, proxy.size.width/10)
                

                ForEach(purchaseManager.products, id: \.id) { item in
                    RoundedRectangle(cornerRadius: 20)
                        .foregroundStyle(item == purchaseManager.choice ? Color(red: 234/255, green: 247/255, blue: 234/255).opacity(0.4): Color.clear)
                        .frame(width: proxy.size.width-58, height: proxy.size.height/12.55)
                        .overlay {
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(lineWidth: 2)
                                .foregroundStyle(Color(red: 234/255, green: 247/255, blue: 234/255))
                            
                            HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(item.displayName)
                                        .font(.custom("Geologica", size: 16))
                                        .fontWeight(.medium)
                                        .foregroundStyle(.white)
                                    
                                    HStack(spacing: 0) {
                                        Text(
                                            "Just".changeLocale(lang: language)
                                            + item.displayPrice
                                            + "per".changeLocale(lang: language)
                                        )
                                        .font(.custom("Geologica", size: 12))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.7)
                                        
                                        Text(
                                            item.displayName == "Weekly" ? "week".changeLocale(lang: language):
                                                item.displayName == "Monthly" ? "month".changeLocale(lang: language):
                                                item.displayName == "Yearly" ? "year".changeLocale(lang: language):
                                                "nil"
                                        )
                                        .font(.custom("Geologica", size: 12))
                                        .foregroundStyle(.white)
                                        
                                    }
                                }
                                if item == purchaseManager.products.first {
                                    Spacer()
                                    
                                    RoundedRectangle(cornerRadius: 79.66)
                                        .frame(width: proxy.size.width/5, height: 26)
                                        .foregroundStyle(Color(red: 245/255, green: 195/255, blue: 31/255))
                                        .overlay {
                                            HStack(spacing: 7.51) {
                                                Text("85% SALE".changeLocale(lang: language))
                                                    .font(.custom("Geologica", size: 14))
                                                    .fontWeight(.medium)
                                                    .foregroundStyle(.white)
                                                    .lineLimit(1)
                                                    .minimumScaleFactor(0.7)
                                                    .aspectRatio(contentMode: .fill)
                                                    .padding(.vertical, 4)
                                                    .padding(.horizontal, 6)
                                            }
                                            .padding(1.37)
                                        }
                                    
                                    Spacer()
                                } else {
                                    Spacer()
                                }
                                VStack(alignment: .leading) {
                                    HStack(spacing: 0) {
                                        Text("$")
                                            .font(.custom("Geologica", size: 16))
                                            .fontWeight(.medium)
                                        Text((item.displayName == "Weekly" ? item.price / 1:
                                                item.displayName == "Monthly" ? item.price / 4.01:
                                                item.displayName == "Yearly" ? item.price / 52:
                                                0),
                                             format: .number
                                            .precision(.fractionLength(2))
                                        )
                                        .font(.custom("Geologica", size: 16))
                                        .fontWeight(.medium)
                                    }
                                    .foregroundStyle(.white)
                                    
                                    Text("per week".changeLocale(lang: language))
                                        .font(.custom("Geologica", size: 12))
                                        .foregroundStyle(.white)
                                }
                            }
                            .padding(.horizontal, 22)
                        }
                        .padding(.top, item == purchaseManager.products.first ? proxy.size.height/17.4: proxy.size.height/63.83)
                        .padding(.leading, 29)
                        .padding(.trailing, 29)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)){
                                purchaseManager.choice = item
                            }
                        }
                }
                
                HStack {
                    Image("paywallShield")
                    Text("Cancel anytime")
                }
                .font(.custom("Geologica", size: 14))
                .foregroundStyle(.white)
                .padding(.top, proxy.size.height/63.83)
                
                Spacer()
            }
            .offset(y: -proxy.size.width/12.86)

            .overlay(alignment: .bottom) {
                Text("Try 3 days free".changeLocale(lang: language))
                    .font(.custom("Geologica", size: 18))
                    .fontWeight(.bold)
                    .foregroundStyle(
                        Color(red: 56/255, green: 147/255, blue: 83/255)
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: proxy.size.height/12.35)
                    .background(
                        Color(red: 234/255, green: 247/255, blue: 234/255)
                    )
                    .cornerRadius(27)
                    .padding(.bottom, Int(proxy.size.height) != 585 ? proxy.size.height/21.88: 13)
                    .padding(.horizontal, 34)
                    .onTapGesture {
                        if let choice = purchaseManager.choice {
                            Task {
                                do {
                                    try await purchaseManager.purchase(choice)
                                } catch {
                                    print(error.localizedDescription)
                                }
                            }
                        }
                        
                    }
            }
            
        }
        .frame(width: screen.width-16, height: screen.height/1.14)
        .background(Color(red: 56/255, green: 147/255, blue: 83/255))
        .clipShape(RoundedCorner(radius: 60, corners: .topLeft))
        .ignoresSafeArea()
        .frame(width: screen.width, height: screen.height, alignment: .bottomTrailing)
        .background(
            Image("PaywallBG")
                .resizable()
                .ignoresSafeArea()
        )
        .padding(.bottom, isFirstAppear ? 0: 100)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    presentationMode.wrappedValue.dismiss()
                    isFirstAppear = false
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showBar = true
                    }
                } label: {
                    Image("xmark")
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.2)) {
                showBar = false
            }
        }
    }
}

#Preview {
    Settings()
}
