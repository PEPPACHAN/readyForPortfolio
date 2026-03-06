






import SwiftUI

struct Goal: View {
    
    let colors = AppColors()
    let screen = UIScreen.main.bounds
    @StateObject private var appProperties = AppProperties.shared
    
    @AppStorage("currentStreak") private var currentStreak: Double = 0
    @AppStorage("recordStreak") private var recordStreak: Double = 0
    @AppStorage("streakTarget") private var streakTarget: Double = 0
    
    @AppStorage("isGoalEdit") private var isGoalEdit = false
    @AppStorage("sliderValue") private var sliderValue: Double = 0
    private let range: ClosedRange<Double> = 0...1825
    private let impact = UIImpactFeedbackGenerator(style: .light)
    
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                VStack {
                    Text("My goal".changeLocale(lang: .lang))
                        .font(.custom("ActayWide-bold", size: 18))
                        .foregroundStyle(.white)
                        .frame(width: .infinity)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.bottom, 20)
                        .padding(.top, 37)
                    
                    VStack(spacing: 0) {
                        Text("You held out".changeLocale(lang: .lang))
                            .font(.custom("Kolobov Lineyka", size: 16))
                            .foregroundStyle(.white.opacity(0.66))
                            .frame(width: .infinity)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.bottom, 5)
                            .padding(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        HStack {
                            Text("\(Int(currentStreak))"+"day".localizedPlural(Int(currentStreak), lang: .lang))
                                .font(.custom("ActayWide-bold", size: 46.69))
                                .foregroundStyle(.white)
                                .padding(.leading)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            
                            Image("fire")
                                .resizable()
                                .frame(width: 42, height: 47)
                            
                            Spacer()
                            
                            Circle()
                                .foregroundStyle(colors.pencilBG)
                                .frame(width: 43)
                                .overlay {
                                    Image(systemName: "pencil")
                                        .font(.system(size: 19, weight: .black))
                                }
                                .onTapGesture {
                                    impact.impactOccurred()
                                    isGoalEdit = true
                                    sliderValue = streakTarget
                                }
                        }
                        .padding(.bottom, 34)
                        
                        RoundedRectangle(cornerRadius: 100)
                            .frame(height: 9)
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(.white.opacity(0.06))
                            .overlay(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 100)
                                    .frame(height: 9)
                                    .frame(width: (screen.width-32)*(appProperties.progress() <= 1 ? appProperties.progress() : 1))
                                    .foregroundStyle(colors.accentColor)
                                    .shadow(color: colors.accentColor, radius: 14.7)
                            }
                            .padding(.bottom, 14)
                            .padding(.leading)
                        
                        HStack {
                            Text("\(Int(appProperties.progress()*100))%")
                            Spacer()
                            Text("100%")
                                .opacity(0.66)
                        }
                        .font(.custom("Kolobov Lineyka", size: 16))
                        .foregroundStyle(.white)
                        .padding(.leading)
                        
                        ScrollView(.vertical) {
                            ZStack {
                                Rectangle()
                                    .frame(width: 4.23)
                                    .padding(.vertical)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 18)
                                    .padding(.bottom, 20)
                                    .foregroundStyle(colors.goalsLineGradient)
                                    .padding(.leading)
                                    .padding(.top, 25)
                                VStack(alignment: .leading) {
                                    ForEach(appProperties.goalsArr.indices) { index in
                                        HStack(spacing: 0) {
                                            Circle()
                                                .foregroundStyle( Int(currentStreak) >= index*10 ? colors.goalsStroke: colors.goalsLockBG)
                                                .frame(width: 42)
                                                .shadow(color:  Int(currentStreak) >= index*10 ? colors.accentColor: Color.clear, radius: 14.7)
                                                .overlay {
                                                    if Int(currentStreak) >= index*10 {
                                                        Image(systemName: "checkmark.circle.fill")
                                                            .foregroundStyle(.white, colors.accentColor)
                                                            .font(.system(size: 30))
                                                        
                                                    } else {
                                                        Image("lock")
                                                            .frame(width: 30)
                                                        
                                                    }
                                                }
                                                .padding(.leading)
                                                .padding(.bottom, 33.96)
                                            
                                            Text( Int(currentStreak) >= index*10 ? appProperties.goalsArr[index].changeLocale(lang: .lang): "")
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .lineLimit(2)
                                                .minimumScaleFactor(0.7)
                                                .padding(.bottom, 33.96)
                                                .padding(.leading, 18)
                                        }
                                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                                    }
                                }
                                .offset(y: 25)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                    .foregroundStyle(.white)
                }
                .frame(maxWidth: screen.width, maxHeight: screen.height)
                .padding(.trailing)
                .background(colors.mainBGColor)
                
                if isGoalEdit {
                    Rectangle()
                        .foregroundStyle(.black.opacity(0.65))
                        .frame(width: screen.width, height: screen.height)
                        .ignoresSafeArea()
                        .onTapGesture {
                            isGoalEdit = false
                        }
                        .overlay {
                            VStack(spacing: 0) {
                                Text("Goal Settings".changeLocale(lang: .lang))
                                    .font(.custom("Kolobov Lineyka", size: 16))
                                    .foregroundStyle(.white.opacity(0.66))
                                    .frame(width: 95)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                    .padding(.bottom, 8)
                                    .padding(.top, 25)
                                
                                Text("\(Int(sliderValue))"+"day".localizedPlural(Int(sliderValue), lang: .lang))
                                    .font(.custom("ActayWide-bold", size: 46.69))
                                    .foregroundStyle(.white)
                                    .frame(width: 250)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                    .padding(.bottom, 28)
                                
                                Slider(value: $sliderValue, in: range)
                                    .padding(.horizontal)
                                    .padding(.bottom, 11)
                                    .tint(colors.accentColor)
                                
                                HStack {
                                    Text("0")
                                    Spacer()
                                    Text("1825")
                                        .opacity(0.66)
                                }
                                .font(.custom("Kolobov Lineyka", size: 16))
                                .foregroundStyle(.white)
                                .padding(.horizontal)
                                .padding(.bottom, 23)
                                
                                Button {
                                    impact.impactOccurred()
                                    appProperties.upgradeTarget(newTarget: sliderValue)
                                    isGoalEdit = false
                                } label: {
                                    Text("Apply".changeLocale(lang: .lang))
                                        .font(.custom("Kolobov Lineyka", size: 16))
                                        .foregroundStyle(.white)
                                        .frame(width: 84)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.7)
                                        .frame(height: 49)
                                        .frame(maxWidth: .infinity)
                                        .background(colors.accentColor)
                                        .cornerRadius(100)
                                        .padding(.horizontal, 53)
                                        .padding(.bottom, 18)
                                }
                                
                            }
                            .frame(height: 269)
                            .frame(maxWidth: .infinity)
                            .background(colors.mainBGColor)
                            .cornerRadius(25)
                            .padding(.horizontal)
                            .offset(y: -100)
                            
                        }
                }
                
            }
        }
        .onDisappear{
            isGoalEdit = false
        }
        
    }
}

#Preview {
    ContentView()
}
