






import SwiftUI
import StoreKit

struct GoalsView: View {
    
    let colors = AppColors()
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var appProperties = AppProperties.shared
    @AppStorage("recordStreak") private var recordStreak: Double = 0
    @AppStorage("executeGoal") private var executeGoal: Int = 0
    let packArr = ["20 DAYS", "15 DAYS", "5 DAYS", "3 DAYS"]
    let streakArr = [20, 15, 5, 3]
    let emojiArr = ["🔥", "👍", "🤝", "😏"]
    let colorsArr = [AppColors().goalsFirstGR, AppColors().goalsSecondGR, AppColors().goalsThirdGR, AppColors().goalsFourGR]
    let screen = UIScreen.main.bounds
    private let impact = UIImpactFeedbackGenerator(style: .light)
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 13) {
                    ForEach(0..<packArr.count) { index in
                        
                        let execution = 4-index
                        
                        VStack(alignment: .leading) {
                            Text("Shock mode".changeLocale(lang: .lang))
                                .font(.custom("Kolobov Lineyka", size: 17.19))
                                .foregroundStyle(.white.opacity(0.41))
                                .frame(width: 96)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            
                            Text(packArr[index].changeLocale(lang: .lang))
                                .font(.custom("ActayWide-bold", size: 55.08))
                                .foregroundStyle(.white)
                                .frame(width: 254, alignment: .leading)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .strikethroughStyle(executeGoal < execution, lineWidth: 3)
                            
                            if Int(recordStreak) < streakArr[index] {
                                let ratio = recordStreak/Double(streakArr[index])
                                
                                
                                Spacer()
                                HStack {
                                    Text(
                                        ratio >= 0.75 ? "You're close..".changeLocale(lang: .lang) :
                                            ratio >= 0.5 ? "Not much left..".changeLocale(lang: .lang) :
                                            ""
                                    )
                                    .font(.custom("ActayWide-bold", size: 18.98))
                                    .foregroundStyle(.white)
                                    .frame(width: 150)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                    
                                    Spacer()
                                    Text(emojiArr[index])
                                        .font(.system(size: 22))
                                        .padding(7.92)
                                        .background(Color.white.opacity(0.17))
                                        .cornerRadius(100)
                                }
                                .padding(.bottom)
                                
                                ProgressView(value: recordStreak, total: Double(streakArr[index]))
                                    .tint(.white)
                                    .scaleEffect(x: 1, y: 2, anchor: .bottom)
                                    .padding(.horizontal, -22)
                                
                            } else if Int(recordStreak) >= streakArr[index] {
                                
                                HStack {
                                    
                                    if executeGoal < execution {
                                        Button(action: {
                                            impact.impactOccurred()
                                            if execution == 0 || execution == 2 || execution == 3 {
                                                requestReview()
                                            }
                                            executeGoal = execution
                                        }) {
                                            Text("Execute".changeLocale(lang: .lang))
                                                .font(.custom("Kolobov Lineyka", size: 16))
                                                .foregroundStyle(.black)
                                                .frame(width: .infinity)
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.7)
                                                .padding(.horizontal, 26)
                                                .padding(.vertical, 11)
                                                .background(Color.white)
                                                .cornerRadius(100)
                                        }
                                    } else {
                                        Text("Executed".changeLocale(lang: .lang))
                                            .font(.custom("Kolobov Lineyka", size: 16))
                                            .foregroundStyle(.black)
                                            .frame(width: .infinity)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                            .padding(.horizontal, 26)
                                            .padding(.vertical, 11)
                                            .background(Color.white)
                                            .cornerRadius(100)
                                            .opacity(0.22)
                                    }
                                    
                                    Spacer()
                                    Text(emojiArr[index])
                                        .font(.system(size: 22))
                                        .padding(7.92)
                                        .background(Color.white.opacity(0.17))
                                        .cornerRadius(100)
                                }
                                .padding(.bottom)
                                
                            }
                        }
                        .frame(height: 171)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 22)
                        .padding(.top, 28)
                        .background(colorsArr[index])
                        .cornerRadius(26)
                        .padding(.horizontal, 17)
                    }
                }
                .padding(.top, hasRoundedCorners() ? 0: 20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)

        .preferredColorScheme(.dark)
    }
}

extension View {
    func requestReview() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
    
    func strikethroughStyle(_ isActive: Bool = true, lineWidth: CGFloat = 1, color: Color = .white) -> some View {
        self.overlay(
            GeometryReader { geometry in
                
                if !isActive {
                    Rectangle()
                        .fill(color)
                        .frame(height: lineWidth)
                        .offset(y: geometry.size.height / 2.1)
                }
            }
        )
    }
}

#Preview {
    GoalsView()
}
