






import SwiftUI
import UserNotifications
import Adapty

struct MainPageView: View {
    @AppStorage("paywall") private var isPaywall = false
    @AppStorage("onboard") private var isOnboardShowen = false
    @AppStorage("remainingTime") private var remainingTime: Double = 0
    @AppStorage("cooldown") private var cooldown: Double = 0
    @AppStorage("selectedDate") private var selectedDate: Double = 0
    @AppStorage("notification") private var isNotification = false
    
    @State private var isDone = false
    
    let screen = UIScreen.main.bounds
    let colors = AppColors()
    
    @StateObject private var purchaseManager = PurchaseManager.shared
    @StateObject private var appProperties = AppProperties.shared
    @State private var isMark = false
    @State private var progress: CGFloat = 0
    @State private var timer: Timer? = nil
    @State private var isDayAdded: Bool = false
    @State private var isTimerActive: Bool = false
    @State private var tabs: Tabs = .home
    private let impact = UIImpactFeedbackGenerator(style: .light)
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                
                switch tabs {
                case .home:
                    home
                case .progress:
                    progressView
                case .goals:
                    goal
                case .settings:
                    settings
                }
                

                HStack(spacing: hasRoundedCorners() ? 20: 15) {
                    VStack(spacing: 13) {
                        Image("home")
                        Text("Home".changeLocale(lang: .lang))
                            .foregroundColor(Color(red: 0.64, green: 0.62, blue: 0.87))
                            .frame(width: 80)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .opacity(tabs == .home ? 1: 0.5)
                    .onTapGesture {
                        impact.impactOccurred()
                        withAnimation(.easeInOut(duration: 0.2)) {
                            tabs = .home
                        }
                    }
                    
                    VStack(spacing: 13) {
                        Image("progress")
                        Text("Progress".changeLocale(lang: .lang))
                            .foregroundColor(Color(red: 0.64, green: 0.62, blue: 0.87))
                            .frame(width: 80)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .opacity(tabs == .progress ? 1: 0.5)
                    .onTapGesture {
                        impact.impactOccurred()
                        withAnimation(.easeInOut(duration: 0.2)) {
                            tabs = .progress
                        }
                    }
                    
                    VStack(spacing: 13) {
                        Image("goals")
                        Text("Goals".changeLocale(lang: .lang))
                            .foregroundColor(Color(red: 0.64, green: 0.62, blue: 0.87))
                            .frame(width: 80)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .opacity(tabs == .goals ? 1: 0.5)
                    .onTapGesture {
                        impact.impactOccurred()
                        withAnimation(.easeInOut(duration: 0.2)) {
                            tabs = .goals
                        }
                    }
                    
                    VStack(spacing: 13) {
                        Image("gear")
                        Text("Settings".changeLocale(lang: .lang))
                            .foregroundColor(Color(red: 0.64, green: 0.62, blue: 0.87))
                            .frame(width: 80)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .opacity(tabs == .settings ? 1: 0.5)
                    .onTapGesture {
                        impact.impactOccurred()
                        withAnimation(.easeInOut(duration: 0.2)) {
                            tabs = .settings
                        }
                    }
                    
                }
                .font(.custom("Kolobov Lineyka", size: 13))
                .padding(.horizontal, 35)
                .minimumScaleFactor(0.7)
                .padding(.top, 10)
            }
            .background(colors.mainBGColor)
        }
        .frame(maxWidth: screen.width, maxHeight: screen.height)
    }
    
    private var home: some View {
        VStack {
            HStack {
                Text("Сontinence".changeLocale(lang: .lang))
                    .foregroundStyle(Color.white)
                    .font(.custom("ActayWide-bold", size: 20))
                    .frame(width: 126)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .onTapGesture {
                        isOnboardShowen = false
                    }
                Spacer()
                Text(!purchaseManager.hasUnlockedPro()
                     ? "Get Premium".changeLocale(lang: .lang): "Activated".changeLocale(lang: .lang))
                    .font(.custom("Kolobov Lineyka", size: 15.02))
                    .foregroundStyle(.white)
                    .frame(width: 110)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 21)
                    .background(colors.getPremiumButtonBG)
                    .cornerRadius(93.48)
                    .onTapGesture {
                        if !purchaseManager.hasUnlockedPro() {
                            impact.impactOccurred()
                            Task {
                                do {
                                    try await purchaseManager.loadProducts(paywall: .paywall)
                                    isPaywall = true
                                } catch {
                                    print("Cannot load paywall main page")
                                }
                            }
                        }
                    }
            }
            .padding(.horizontal)
            
            Girls()
        }
        .padding(.top, 8)
        .overlay(alignment: .bottomTrailing, content: {
            NavigationLink {
                MarkDay()
            } label: {
                HStack(spacing: 7) {
                    Image("fire")
                        .padding(.trailing, 2)
                        .padding(.leading, 12)
                    Text("Track".changeLocale(lang: .lang))
                    Image("nextArrow")
                        .padding(.trailing, 7)
                }
                .font(.custom("Kolobov Lineyka", size: 15))
                .foregroundStyle(.white)
                .frame(height: 40)
                .background(
                    LinearGradient(
                        stops: [
                            Gradient.Stop(color: Color(red: 0.38, green: 0.34, blue: 0.88), location: 0.00),
                            Gradient.Stop(color: Color(red: 0.25, green: 0.2, blue: 0.76), location: 1.00),
                        ],
                        startPoint: UnitPoint(x: 0.05, y: 0.19),
                        endPoint: UnitPoint(x: 1.02, y: 0.71)
                    )
                )
                .clipShape(Capsule())
            }
            .padding(.trailing, 17)
            .padding(.bottom, 21)
            
        })
        .onAppear {
            appProperties.returnData()
        }
        
    }
    
    private var progressView: some View {
        VStack(spacing: 30) {
            HStack {
                Text("Progress".changeLocale(lang: .lang))
                    .font(.custom("ActayWide-bold", size: 20))
                    .foregroundStyle(.white)
                
                Spacer()
                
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
            }
            .padding(.horizontal, 17)
            
            Progress()
        }
        .onAppear {
            appProperties.returnData()
        }
        .padding(.top, 8)
    }
    
    private var goal: some View {
        VStack {
            HStack {
                Text("Goals".changeLocale(lang: .lang))
                    .font(.custom("ActayWide-bold", size: 20))
                    .foregroundStyle(.white)
                    .frame(width: .infinity)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                
                Spacer()
                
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
                
            }
            .padding(.horizontal, 17)
            
            GoalsView()
        }
        .onAppear {
            appProperties.returnData()
        }
        .padding(.top, 8)
    }
    
    private var settings: some View {
        VStack(spacing: 30) {
            HStack {
                Text("Settings".changeLocale(lang: .lang))
                    .font(.custom("ActayWide-bold", size: 20))
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(.leading, 17)
            
            Settings()
        }
        .onAppear {
            appProperties.returnData()
        }
        .padding(.top, 8)
    }
    
}


extension MainPageView {
    func loadProfileFromUserDefaults() -> AdaptyProfile? {
        guard let savedData = UserDefaults.standard.data(forKey: "adaptyProfile") else {
            return nil
        }
        
        do {

            let decoder = JSONDecoder()
            let profile = try decoder.decode(AdaptyProfile.self, from: savedData)
            print(profile)
            return profile
        } catch {
            print("Ошибка при загрузке профиля: \(error)")
            return nil
        }
    }
    
    enum Tabs {
        case home
        case progress
        case goals
        case settings
    }
    
    private func dayNumber(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private func formattedDate(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM"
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
    
    private func startFilling() {
        if cooldown == 0 {
            if timer == nil {
                timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
                    if progress < 1.0 {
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
    









    

















}

#Preview {
    ContentView()
}





























































































































































































































































