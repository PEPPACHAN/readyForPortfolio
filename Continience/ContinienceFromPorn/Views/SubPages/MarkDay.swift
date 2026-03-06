






import SwiftUI

struct MarkDay: View {
    
    @StateObject private var appProperties = AppProperties.shared
    @State private var isGoalView: Bool = false
    @State private var isMark = false
    @State private var isDayAdded: Bool = false
    @AppStorage("remainingTime") private var remainingTime: Double = 0
    @AppStorage("cooldown") private var cooldown: Double = 0
    @AppStorage("clickAmount") private var clickAmount: Int = 3
    @State private var progress: CGFloat = 0
    @State private var isTimerActive: Bool = false
    @State private var timer: Timer? = nil
    @Environment(\.presentationMode) private var presentationMode
    
    let screen = UIScreen.main.bounds
    let colors = AppColors()
    let calendar = Calendar.current
    let today = Date()
    let daysArr = ["M", "T", "W", "T", "F", "S", "S"]
    var weekDays: [Date] {
        guard let weekInterval = calendar.dateInterval(of: .weekOfMonth, for: today) else { return [] }
        let startDate = weekInterval.start
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: startDate) }
    }
    private let impact = UIImpactFeedbackGenerator(style: .light)
    private let impactHold = UIImpactFeedbackGenerator(style: .soft)
    
    var body: some View {
        
        ZStack {
            Circle()
                .frame(width: 811)
                .ignoresSafeArea()
                .offset(y: -220)
                .foregroundStyle(colors.circleBG)
            
            VStack {
                HStack {
                    Text(formattedDate(for: today))
                        .font(.custom("Kolobov Lineyka", size: 16))
                        .foregroundColor(.white.opacity(0.66))
                        .frame(width: 71)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    
                    Spacer()
                    
                    NavigationLink {
                        YearCalendarView()
                    } label: {
                        Image("calendar")
                    }
                    
                }
                .frame(width: screen.width-34)
                .padding(.bottom, 28)
                .padding(.top, screen.height/10)
                

                HStack(spacing: 16) {
                    ForEach(daysArr.indices) { index in
                        VStack {
                            ZStack {
                                Text(daysArr[index])
                                    .font(.custom("Kolobov Lineyka", size: 15))
                                    .foregroundStyle(.white.opacity(0.41))
                                    .offset(y: -20)
                                
                                Text("\(dayNumber(weekDays[index]))")
                                    .font(.custom("Kolobov Lineyka", size: 16))
                                    .foregroundStyle(.white)
                                    .frame(width: 38, height: 38)
                                    .offset(y: 1)
                                    .background(calendar.isDateInToday(weekDays[index]) ? colors.accentColor : Color.white.opacity(0.07))
                                    .clipShape(Circle())
                                    .offset(y: 10)
                                
                            }
                        }
                    }
                }
                .padding(.horizontal, 15)
                .padding(.bottom, 44-16)
                
                daysProgress()
                
                
                HStack {
                    Text("this is ".changeLocale(lang: .lang)+" \(appProperties.progress() > 0 ? Int(appProperties.progress()*100): 0)% "+" of the goal".changeLocale(lang: .lang))
                        .frame(width: 143)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .offset(y: 1)
                    Image(systemName: "chevron.right")
                }
                .font(.custom("Kolobov Lineyka", size: 15))
                .foregroundStyle(colors.targetPersentFG)
                .padding(.leading, 18)
                .padding(.trailing, 13)
                .padding(.vertical, 10)
                .background(colors.targetPersentBG)
                .cornerRadius(100)
                .onTapGesture {
                    impact.impactOccurred()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isGoalView = true
                    }
                }
                
                Spacer()
                
                VStack(spacing: 13) {
                    Image("mark day")
                    Text("Mark day".changeLocale(lang: .lang))
                        .font(Font.custom("Kolobov Lineyka", size: 16))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.68))
                        .frame(maxWidth: .infinity, alignment: .top)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .onTapGesture {
                    impact.impactOccurred()
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isMark = true
                    }
                }
                
                Spacer()
                
            }
            
            if isGoalView {
                Rectangle()
                    .foregroundStyle(.black.opacity(0.65))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea(.all)
            }
            
            if isMark {
                ZStack {
                    Rectangle()
                        .foregroundStyle(.black.opacity(0.65))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .ignoresSafeArea(.all)
                        .onTapGesture {
                            isMark = false
                        }
                    
                    markDay()
                    
                    HStack {
                        Circle()
                            .foregroundStyle(.white.opacity(0.15))
                            .frame(width: 41)
                            .overlay {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 20))
                                    .foregroundStyle(.white)
                            }
                        Text("New day added".changeLocale(lang: .lang))
                            .font(.custom("Kolobov Lineyka", size: 17.5))
                            .foregroundStyle(.white)
                            .frame(width: 160)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(width: .infinity, height: 45)
                    .padding(.trailing, 21)
                    .padding([.top, .bottom, .leading], 2)
                    .background(colors.accentColor)
                    .opacity(isDayAdded ? 1 : 0)
                    .cornerRadius(116.67)
                    .padding(.top, 48)
                    .offset(y: -350)
                }
            }
            
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Image("backButton")
                    .resizable()
                    .frame(width: 40, height: 40)
                    .padding(.top, 8)
                    .onTapGesture {
                        impact.impactOccurred()
                        presentationMode.wrappedValue.dismiss()
                    }
            }
            
            ToolbarItem(placement: .principal) {
                Text("Track".changeLocale(lang: .lang))
                    .font(.custom("Actay Wide", size: 20))
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.top, 8)
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                
                HStack {
                    Circle()
                        .foregroundStyle(.white.opacity(0.15))
                        .frame(width: 35)
                        .overlay {
                            Image("fire")
                                .resizable()
                                .frame(width: 27, height: 27)
                        }
                    Text("\(Int(appProperties.streak))")
                        .font(.custom("Kolobov Lineyka", size: 17.5))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                }
                .frame(height: 35)
                .padding(.trailing, 19)
                .padding(2)
                .background(colors.accentColor)
                .cornerRadius(116.67)
                .padding(.top, 8)
                
            }
        }
        .frame(width: screen.width, height: screen.height)
        .background(colors.mainBGColor)
        .sheet(isPresented: $isGoalView) {
            if #available(iOS 16.0, *) {
                Goal()
                    .presentationDetents([.height(600), .height(hasRoundedCorners() ? 850: 500)])
            } else {
                Goal()
            }
        }
        
    }
    
}

extension MarkDay {
    
    private func formattedDate(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM"
        return formatter.string(from: date)
    }
    
    private func dayNumber(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private func daysProgress() -> some View {
        VStack {
            ZStack {
                Circle()
                    .stroke(colors.mainObjectBG, lineWidth: 5.45)
                    .frame(width: 233, height: 233)
                

                Circle()
                    .trim(from: 0.0, to: appProperties.progress())
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [colors.accentColor]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 233, height: 233)
                    .animation(.easeInOut(duration: 0.2), value: appProperties.progress())
                    .shadow(color: colors.accentColor, radius: 8.01)
                
                VStack(spacing: 4) {
                    Text("You held out".changeLocale(lang: .lang))
                        .font(.custom("Kolobov Lineyka", size: 16))
                        .foregroundStyle(.white.opacity(0.66))
                        .frame(width: 150)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    
                    Text("\(Int(appProperties.streak))"+"day".localizedPlural(Int(appProperties.streak), lang: .lang))
                        .font(.custom("ActayWide-Bold", size: 37.3))
                        .foregroundStyle(.white)
                        .frame(width: 170)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .padding()
        }
    }
    
    private func startFilling() {
        if cooldown == 0 {
            if timer == nil {
                timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
                    if progress < 1.0 {
                        print(1)
                        impactHold.impactOccurred()
                        progress += 0.02
                    } else {
                        stopFilling(true)
                        timer?.invalidate()
                        timer = nil
                    }
                }
            }
        }
    }
    
    private func stopFilling(_ isDone: Bool) {
        if cooldown == 0 && isDone {
            print(2)
            impact.impactOccurred()
            timer?.invalidate()
            timer = nil
            startTimer()
            appProperties.streakUp()

            withAnimation(.easeInOut(duration: 0.2)) {
                isDayAdded = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2){
                withAnimation(.easeInOut(duration: 0.2)) {
                    isDayAdded = false
                }
            }
            progress = 0
        } else {
            timer?.invalidate()
            timer = nil
            progress = 0
        }
    }
    
    private func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            let currentTime = Date().timeIntervalSince1970
            cooldown = max(remainingTime - currentTime, 0)
            
            if !isTimerActive {
                timer.invalidate()
            }
            
            if remainingTime <= 0 {
                timer.invalidate()
                appProperties.resetTimer()
            }
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    private func markDay() -> some View {
        VStack(spacing: 0) {
            Text("If you lasted the day".changeLocale(lang: .lang))
                .font(.custom("Kolobov Lineyka", size: 16))
                .foregroundStyle(.white.opacity(0.66))
                .frame(width: 250)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.bottom, 8)
            Text("\(Int(appProperties.streak))"+"day".localizedPlural(Int(appProperties.streak), lang: .lang))
                .font(.custom("ActayWide-Bold", size: 55.94))
                .foregroundStyle(.white)
                .frame(width: 250)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.bottom, 17)
            
            ZStack {
                
                RoundedRectangle(cornerRadius: 100)
                    .frame(width: 255, height: 49)
                    .foregroundStyle(colors.mainBGColor)
                    .padding(.horizontal, 54)
                    .shadow(color: colors.accentColor, radius: 14.7)
                
                RoundedRectangle(cornerRadius: 100)
                    .mask {
                        Rectangle()
                            .frame(width: 255, height: 49)
                            .foregroundStyle(colors.mainBGColor)
                            .padding(.horizontal, 54)
                            .offset(x: cooldown == 0 ? -255+(progress*255): -255)
                    }
                    .frame(width: 255, height: 49)
                    .foregroundStyle(colors.accentColor)
                    .padding(.horizontal, 54)
                
                Text(cooldown == 0 ? "Hold it here".changeLocale(lang: .lang): formatTime(cooldown))
                    .font(.custom("Kolobov Lineyka", size: 16))
                    .foregroundStyle(cooldown == 0 ? .white: colors.timerFG)
                    .frame(width: 84)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { _ in
                                startFilling()
                            }
                            .onEnded { _ in
                                if cooldown == 0 {
                                    stopFilling(false)
                                }
                            }
                    )
            }
            
        }
        .onAppear {
            isTimerActive = true
            startTimer()
        }
        .onDisappear {
            isTimerActive = false
        }
        .padding(.vertical, 25)
        .background(colors.mainBGColor)
        .cornerRadius(25)
        .padding(.horizontal, 15)
    }
    
}

#Preview {
    ContentView()
}
