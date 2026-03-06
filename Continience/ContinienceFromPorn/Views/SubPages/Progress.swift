






import SwiftUI
import StoreKit

struct Progress: View {
    
    @Environment(\.presentationMode) var presentationMode
    let colors = AppColors()
    let screen = UIScreen.main.bounds
    @AppStorage("awardsArray") private var awardsArr: Int = -1
    @AppStorage("clickAmount") private var clickAmount: Int = 3
    @AppStorage("recordStreak") private var recordStreak: Double = 0
    @AppStorage("paywall") private var isPaywall = false
    @StateObject private var appProperties = AppProperties.shared
    @StateObject private var purchaseManager = PurchaseManager.shared
    private let impact = UIImpactFeedbackGenerator(style: .light)
    
    let awardsImg = ["PaywallLogo1", "PaywallLogo2", "PaywallLogo3", "gold", "silver", "iron", "bronza", "latun"]
    let awardsText = ["50 days + 25 touches", "35 days + 20 touches", "25 days + 15 touches", "15 days + 12 touches", "10 days + 10 touches", "5 days + 5 touches", "3 days + 3 touches", "1 day + 1 touch"]
    let awardsTargets: [CGFloat] = [100, 50, 35, 25, 15, 10, 5, 1]
    
    var body: some View {
        ZStack {
            VStack {
                HStack {
                    Text("My awards".changeLocale(lang: .lang)+" ")
                        .foregroundStyle(.white.opacity(0.41))
                    Text("\(awardsArr+1)/8")
                        .foregroundStyle(.white)
                }
                
                if awardsArr > -1 {
                    
                    let numberOfAwards = awardsArr + 1
                    var allIndices = (0...awardsArr).map { 7 - $0 }
                    let displayIndices = Array(allIndices.suffix(3))
                    
                    ZStack {
                        ForEach(0..<3) { index in
                            if index < displayIndices.count {
                                Image(awardsImg[displayIndices[index]])
                                    .resizable()
                                    .offset(x: CGFloat(30*index))
                                
                            }
                        }
                    }
                    .frame(width: 70, height: 55)
                    .aspectRatio(contentMode: .fit)
                    .offset(x: -40)
                }
            }
            .padding(17)
            .position(x: screen.midX/2.3, y: screen.minY)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 15) {
                    ForEach(0..<4) { index in
                        HStack(spacing: 17) {
                            

                            VStack(spacing: 13) {
                                Image(awardsImg[index*2])
                                    .frame(height: 85)
                                    .padding(.top)
                                
                                if recordStreak < awardsTargets[index*2] {
                                    Text(awardsText[index*2].changeLocale(lang: .lang))
                                    Spacer()
                                    ProgressView(value: appProperties.streak, total: awardsTargets[index*2])
                                        .tint(.white)
                                        .scaleEffect(x: 1, y: 2, anchor: .bottom)
                                } else {
                                    if 8-awardsArr > index*2+1 {
                                        Button(action: {

                                            impact.impactOccurred()
                                            awardsArr = 7-index*2
                                            print(awardsArr)





























                                            
                                            if awardsArr == 6 {
                                                requestReview()
                                            }










                                        }) {
                                            Text("Claim".changeLocale(lang: .lang))
                                                .font(.custom("Kolobov Lineyka", size: 16))
                                                .foregroundStyle(.black)
                                                .padding(.horizontal, 26)
                                                .padding(.vertical, 12)
                                                .background(Color.white)
                                                .cornerRadius(100)
                                        }
                                        .padding(.bottom, 16)
                                    } else {
                                        Text("Claimed".changeLocale(lang: .lang))
                                            .font(.custom("Kolobov Lineyka", size: 16))
                                            .foregroundStyle(.black)
                                            .padding(.horizontal, 26)
                                            .padding(.vertical, 12)
                                            .background(Color.white.opacity(0.6))
                                            .cornerRadius(100)
                                            .padding(.bottom, 16)
                                    }
                                }
                            }
                            .font(.custom("Kolobov Lineyka", size: 16))
                            .foregroundStyle(.white)
                            .frame(width: 180, height: 171, alignment: .center)
                            .background(colors.accentGradient)
                            .cornerRadius(26)
                            

                            VStack(spacing: 13) {
                                Image(awardsImg[index*2+1])
                                    .frame(height: 85)
                                    .padding(.top)
                                
                                if recordStreak < awardsTargets[index*2+1] {
                                    
                                    Text(awardsText[index*2+1].changeLocale(lang: .lang))
                                    Spacer()
                                    ProgressView(value: appProperties.streak, total: awardsTargets[index*2+1])
                                        .tint(.white)
                                        .scaleEffect(x: 1, y: 2, anchor: .bottom)
                                } else {
                                    if 7-awardsArr > index*2+1 {
                                        Button(action: {
                                            

                                            impact.impactOccurred()
                                            awardsArr = 5-(index*2)+1
                                            print(awardsArr)





























                                            
                                            if awardsArr == 6 {
                                                requestReview()
                                            }
                                            



                                            
                                        }) {
                                            Text("Claim".changeLocale(lang: .lang))
                                                .font(.custom("Kolobov Lineyka", size: 16))
                                                .foregroundStyle(.black)
                                                .padding(.horizontal, 26)
                                                .padding(.vertical, 12)
                                                .background(Color.white)
                                                .cornerRadius(100)
                                        }
                                        .padding(.bottom, 16)
                                    } else {
                                        Text("Claimed".changeLocale(lang: .lang))
                                            .font(.custom("Kolobov Lineyka", size: 16))
                                            .foregroundStyle(.black)
                                            .padding(.horizontal, 26)
                                            .padding(.vertical, 12)
                                            .background(Color.white.opacity(0.6))
                                            .cornerRadius(100)
                                            .padding(.bottom, 16)
                                    }
                                }
                            }
                            .font(.custom("Kolobov Lineyka", size: 16))
                            .foregroundStyle(.white)
                            .frame(width: 180, height: 171, alignment: .center)
                            .background(colors.accentGradient)
                            .cornerRadius(26)
                            
                        }
                    }
                }
            }
            .padding(.top, 30)
            .padding(.top, awardsArr == -1 ? 0: 30)
        }
        .frame(maxWidth: screen.width, maxHeight: screen.height)

        .navigationBarBackButtonHidden(true)
    }
}

extension Progress {
    func requestReview() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#Preview {
    Progress()
}
