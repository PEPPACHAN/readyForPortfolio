
import SwiftUI

struct PW: View {
    @AppStorage("pw") private var pw: Bool = true
    @AppStorage("isFirstPurchase") private var isFirstPurchase: Bool = true
    @AppStorage("isFirstLaunch") private var isFirstLaunch: Bool = true
    private let perv = ["Unlimited scans", "Unlock All Info", "10 000+ insects"]
    @EnvironmentObject private var purch: PurchMan
    
    var body: some View {
        VStack(spacing: 0) {
            Image("loadingIcon")
                .resizable()
                .frame(width: .size.width/2.62, height: .size.height/6.04)
                .padding(.bottom, 25)
            
            Text("Upgrade plan".translate())
                .font(.geologica(size: 23.08798, weight: .semibold))
                .padding(.bottom, 12.04)
            
            Text("Get all the features of the app".translate())
                .font(.geologica(size: 15.52727))
                .foregroundStyle(.black.opacity(0.38))
                .padding(.bottom, .size.width < CGFloat(393) ? 16: 52.96)
            
            VStack(alignment: .leading, spacing: 18) {
                ForEach(0..<3) { index in
                    HStack(spacing: 14.09) {
                        Image("check")
                        Text(perv[index].translate())
                            .font(.geologica(size: 17.89248))
                            .foregroundStyle(.black)
                    }
                }
            }
            .padding(.bottom, .size.width < CGFloat(393) ? 16: 52.33)
            
            VStack(spacing: 9) {
                ForEach(purch.prods) { prod in
                    RoundedRectangle(cornerRadius: 19)
                        .frame(maxWidth: .infinity)
                        .frame(height: 77)
                        .foregroundStyle(.white.opacity(0.66))
                        .overlay(
                            RoundedRectangle(cornerRadius: 19)
                                .inset(by: 1)
                                .stroke(purch.select == prod ? Color(red: 0.16, green: 0.82, blue: 0.18): .clear, lineWidth: 2)
                            
                        )
                        .overlay {
                            HStack {
                                VStack(alignment: .leading, spacing: 4.89) {
                                    Text(prod.title.translate())
                                        .font(.geologica(size: 16.8525, weight: .bold))
                                    
                                    if let _ = prod.subscription?.introductoryOffer {
                                        Text("3-day free trial".translate())
                                            .font(.geologica(size: 13.15552, weight: .medium))
                                            .foregroundColor(Color(red: 0.44, green: 0.45, blue: 0.43))
                                    } else {
                                        Text("Just"+" "+prod.displayPrice+" "+prod.per)
                                            .font(.geologica(size: 13.15552, weight: .medium))
                                            .foregroundColor(Color(red: 0.44, green: 0.45, blue: 0.43))
                                    }
                                }
                                
                                Spacer()
                                if prod.title == "Yearly Access" {
                                    Text("85% SALE".translate())
                                        .font(.geologica(size: 13.15552, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .padding(.vertical, 5)
                                        .padding(.horizontal, 10)
                                        .background(Color(red: 0.16, green: 0.82, blue: 0.18))
                                        .clipShape(Capsule())
                                    
                                    Spacer()
                                }
                                
                                VStack(alignment: .leading, spacing: 4.89) {
                                    Text("\(prod.displayPrice.first ?? "$")\(String(format: "%.1f", prod.deli(of: .week)))")
                                        .fontWeight(.semibold)
                                    Text("per week".translate())
                                }
                                .font(.geologica(size: 13.15552))
                            }
                            .padding(.horizontal, 24)
                        }
                        .shadow(color: .white.opacity(0.25), radius: 0, x: 0, y: 0)
                        .opacity(purch.select == prod ? 1: 0.66)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                purch.select = prod
                            }
                        }
                }
            }
            .padding(.bottom, 26)
            
            Button {
                purch.purchase()
            } label: {
                Text(isFirstPurchase ? "Try For Free".translate(): "Purchase".translate())
                    .font(.geologica(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 57)
                    .background(Color(red: 0.16, green: 0.82, blue: 0.18))
                    .clipShape(Capsule())
                    .padding(.horizontal, 12)
                    .padding(.bottom, 26)
            }
            
            HStack {
                Button {
                    purch.rest()
                } label: {
                    Text("Restore".translate())
                }
                Spacer()
                Button {
                    if let url = URL(string: "Terms") {
                       UIApplication.shared.open(url)
                    }
                } label: {
                    Text("Terms".translate())
                }
                Spacer()
                Button {
                    if let url = URL(string: "Privacy-Policy") {
                       UIApplication.shared.open(url)
                    }
                } label: {
                    Text("Privacy".translate())
                }

            }
            .font(.inter(size: 14.09706))
            .foregroundStyle(.black)
            .padding(.horizontal, 23)
            
        }
        .foregroundColor(.black)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .topTrailing, content: {
            Image(systemName: "xmark")
                .foregroundStyle(Color(red: 0.03, green: 0.03, blue: 0.03).opacity(0.2))
                .onTapGesture {
                    pw = false
                    isFirstLaunch = false
                }
        })
        .padding(.horizontal, 15)
        .overlay(alignment: .trailing, content: {
            Image("cowPW")
        })
        .background(
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 0.91, green: 1, blue: 0.65), location: 0.00),
                    Gradient.Stop(color: Color(red: 0.88, green: 0.96, blue: 0.81), location: 0.59),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
        )
    }
}

#Preview {
    PW()
}


