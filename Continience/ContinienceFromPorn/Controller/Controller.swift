






import SwiftUI
import StoreKit
import AVKit
import ApphudSDK
import Adapty

struct VideoPlayerView: UIViewControllerRepresentable {
    var videoURL: URL
    @Binding var isPlaying: Bool

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let player = AVPlayer(url: videoURL)
        player.currentItem?.preferredForwardBufferDuration = 30
        player.volume = 0

        let playerViewController = AVPlayerViewController()
        playerViewController.player = player
        playerViewController.showsPlaybackControls = false
        playerViewController.videoGravity = .resizeAspectFill
        
        let duration = player.currentItem?.asset.duration
        let targetTime = CMTimeSubtract(duration ?? CMTime.zero, CMTimeMake(value: 1, timescale: 1))
        
        player.addPeriodicTimeObserver(forInterval: CMTime(seconds: 0.1, preferredTimescale: 1000), queue: .main) { time in
            if time >= targetTime {
                player.pause()
                isPlaying = false
            }
        }

        return playerViewController
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        if isPlaying {
            uiViewController.player?.play()
        } else {
            uiViewController.player?.pause()
        }
    }
}


struct AppColors {
    let mainBGColor = Color(red: 18/255, green: 18/255, blue: 18/255)
    let accentColor = Color(red: 97/255, green: 85/255, blue: 1)
    let paymentBoxAccent = Color(red: 54/255, green: 47/255, blue: 136/255)
    let mainObjectBG = Color(red: 42/255, green: 42/255, blue: 42/255)
    let circleBG = Color(red: 26/255, green: 26/255, blue: 26/255)
    let pencilBG = Color(red: 29/255, green: 29/255, blue: 29/255)
    let bodyTextColor = Color(red: 174/255, green: 174/255, blue: 174/255)
    let checkmarkCircleBG = Color(red: 39/255, green: 39/255, blue: 39/255)
    let accentGradient = LinearGradient(colors: [Color(red: 54/255, green: 47/255, blue: 136/255), Color(red: 97/255, green: 85/255, blue: 1)], startPoint: .bottomLeading, endPoint: .topTrailing)
    let getPremiumButtonBG = LinearGradient(colors: [Color(red: 97/255, green: 85/255, blue: 1), Color(red: 63/255, green: 51/255, blue: 195/255)], startPoint: .leading, endPoint: .trailing)
    let goalsLineGradient = LinearGradient(colors: [Color(red: 97/255, green: 85/255, blue: 1), Color(red: 97/255, green: 85/255, blue: 1), Color(red: 97/255, green: 85/255, blue: 1)], startPoint: .top, endPoint: .bottom)
    let saleBG = Color(red: 84/255, green: 75/255, blue: 191/255)
    let targetPersentFG = Color(red: 164/255, green: 159/255, blue: 223/255)
    let targetPersentBG = Color(red: 71/255, green: 71/255, blue: 76/255)
    let cancelFG = Color(red: 76/255, green: 76/255, blue: 76/255)
    let cancelBG = Color(red: 41/255, green: 41/255, blue: 41/255)
    let timerFG = Color(red: 100/255, green: 100/255, blue: 100/255)
    let goalsStroke = Color(red: 164/255, green: 159/255, blue: 223/255)
    let goalsLockBG = Color(red: 30/255, green: 30/255, blue: 30/255)
    let calendarDays = Color(red: 106/255, green: 106/255, blue: 106/255)
    let calendarWeekday = Color(red: 53/255, green: 53/255, blue: 53/255)
    let goalsFourGR = LinearGradient(colors: [Color(red: 136/255, green: 47/255, blue: 94/255), Color(red: 224/255, green: 85/255, blue: 168/255)], startPoint: .bottomLeading, endPoint: .topTrailing)
    let goalsThirdGR = LinearGradient(colors: [Color(red: 99/255, green: 47/255, blue: 136/255), Color(red: 161/255, green: 85/255, blue: 224/255)], startPoint: .bottomLeading, endPoint: .topTrailing)
    let goalsSecondGR = LinearGradient(colors: [Color(red: 47/255, green: 136/255, blue: 136/255), Color(red: 68/255, green: 205/255, blue: 169/255)], startPoint: .bottomLeading, endPoint: .topTrailing)
    let goalsFirstGR = LinearGradient(colors: [Color(red: 54/255, green: 47/255, blue: 136/255), Color(red: 97/255, green: 85/255, blue: 224/255)], startPoint: .bottomLeading, endPoint: .topTrailing)
    
}


@MainActor
final class PurchaseManager: ObservableObject {
    
    static let shared = PurchaseManager()
    
    @Published var choice: AdaptyPaywallProduct?
    @AppStorage("paywall") private var isPaywall = false
    @AppStorage("mainPage") private var isMainPage = true
    @AppStorage("language") private var lang = "en"
    
    var products: [AdaptyPaywallProduct] = []
    @Published private var paywall: AdaptyPaywall?
    @Published var profile: AdaptyProfile?


    
    init() {
        hasUnlockedPro()
    }
    
    enum PaywallIds: String {
        case onboard = "onboard"
        case paywall = "paywall"
    }
    
    func loadProducts(paywall ids: PaywallIds) async throws {

        do {
            self.paywall = try await Adapty.getPaywall(placementId: ids.rawValue, locale: lang)
            
            guard let paywall = paywall else { return }
            
            try await Adapty.logShowPaywall(paywall)
            
            self.products = try await Adapty.getPaywallProducts(paywall: paywall).sorted {
                guard let price1 = $0.sk2Product?.price, let price2 = $1.sk2Product?.price else { return false }
                return price1 > price2
            }
            
            print("\n\n\n", products)
            
            self.choice = products.first
            
        } catch {
            print(error.localizedDescription)
        }
        
    }
    
    func hasUnlockedPro() -> Bool {
#if DEBUG
        return true
#endif
#if !DEBUG
        return UserDefaults.standard.bool(forKey: "haspro")
#endif
    }
    
    func purchase() {
        guard let choice = choice else { return }
        Task {
            do {
                let info = try await Adapty.makePurchase(product: choice)
                hasUnlockedPro()
                UserDefaults.standard.set(info.isPurchaseSuccess, forKey: "haspro")
                print("Info: ", info)

                closePaywall()
            } catch {

                print("purch error: ", error.localizedDescription)

            }
        }
    }
    
    func restore() {
        Task {
            do {
                let restore = try await Adapty.restorePurchases()
                let result = restore.accessLevels["premium"]?.isActive ?? false
                
                 UserDefaults.standard.set(result, forKey: "haspro")
                
            } catch {
                print("restore error: ", error.localizedDescription)
            }
        }
    }
    
    func closePaywall() {
        products = []
        self.paywall = nil
        isMainPage = true
        isPaywall = false
    }
    
}



final class AppProperties: ObservableObject {
    static let shared = AppProperties()
    
    
    @Published var articleImages = ["firstArt", "secondArt", "thirdArt", "fourthArt", "fifthArt"]
    @Published var articleTitles = ["The Mental Health Benefits of Abstaining from Pornography", "How Masturbation Impacts Your Energy Levels and Well-being", "Breaking the Cycle: How to Overcome Addiction to Pornography", "The Impact of Pornography on Relationships and Intimacy", "Why You Should Consider a Porn Detox: A Journey Toward Personal Growth"]
    @Published var articleReadingTime = ["≈ 3min", "≈ 2min", "≈ 3min", "≈ 2min", "≈ 2min"]
    
    
    @Published var articleBody = [
        "In today’s digital age, pornography is more accessible than ever before. While it may seem harmless or even entertaining at first, there are several reasons why abstaining from it can lead to a significant improvement in mental health.\n\nPornography and Brain Chemistry:\n\nWhen we engage with pornography, the brain releases dopamine, a chemical associated with pleasure and reward. However, over time, this can alter the brain's natural dopamine response, leading to a need for more intense or frequent stimuli to experience the same level of satisfaction. This can result in an unhealthy cycle, where the brain becomes reliant on external stimuli for pleasure, making it difficult to enjoy other aspects of life.\n\nAnxiety and Depression:\n\nStudies suggest that excessive consumption of pornography can be linked to increased symptoms of anxiety and depression. These effects are partly due to the way pornography changes the brain's reward system, but also because it often leads to feelings of guilt, shame, and isolation. People may use pornography as a form of escapism, which can temporarily reduce stress, but in the long term, it often exacerbates negative emotions.\n\nImproved Focus and Motivation:\n\nOne of the immediate benefits of reducing or eliminating pornography consumption is a noticeable improvement in focus and motivation. As the brain recalibrates and no longer depends on constant stimulation, people often find it easier to focus on daily tasks, whether it's work, study, or personal projects. This can lead to improved productivity and a sense of accomplishment.\n\nBetter Self-Esteem:\n\nPornography often portrays an unrealistic and distorted view of sex and relationships. This can lead to feelings of inadequacy or body image issues for those who feel they don't measure up to the idealized figures they see on screen. By avoiding pornography, individuals can cultivate a healthier and more realistic sense of self-worth, improving their overall mental well-being.",
        "Masturbation is a natural part of human sexuality, but like many behaviors, it can become problematic if done excessively. In this article, we will explore how frequent masturbation can affect your energy levels and overall well-being.\n\nPhysical Exhaustion\n\nAlthough masturbation is not inherently harmful, frequent masturbation can lead to physical fatigue. After orgasm, the body releases a combination of chemicals, including prolactin, which is associated with relaxation and a sense of tiredness. This natural response can lead to a temporary decrease in energy levels, making you feel sluggish or less motivated to engage in other activities.\n\nMental Clarity\n\nExcessive masturbation can also affect mental clarity. The energy expended in seeking out and indulging in sexual stimulation can create a temporary fog in the mind, diminishing the ability to concentrate or think clearly. In some cases, this can lead to a decline in cognitive performance and difficulty staying focused on tasks.\n\nEmotional Consequences\n\nWhile masturbation itself is not inherently shameful, excessive or compulsive masturbation can often be accompanied by feelings of guilt, shame, or self-judgment. These negative emotions can affect one's self-esteem and create an unhealthy cycle, where individuals feel trapped in their behavior and struggle to break free.\n\nAlternative Ways to Boost Energy\n\nRather than relying on masturbation to cope with stress or boredom, there are healthier alternatives to boost energy levels. Regular exercise, proper sleep, eating nutritious foods, and engaging in hobbies can all help replenish your physical and mental energy, leading to better overall well-being",
        "Pornography addiction is a real and growing concern, especially in a world where access to explicit content is just a click away. If you’ve found yourself caught in this cycle, know that there are steps you can take to break free and regain control of your life.\n\nUnderstanding Addiction\n\nPornography can be highly addictive because of its ability to activate the brain’s reward system. Over time, the brain becomes desensitized to normal stimuli and craves more extreme content to achieve the same level of satisfaction. Just like any other form of addiction, this cycle can be difficult to break, but understanding it is the first step toward healing.\n\nCreating a Support System\n\nOne of the most effective ways to overcome a pornography addiction is by reaching out for help. Whether it’s a trusted friend, a support group, or a therapist, having a network of people who understand and support your journey is invaluable. Talking about your struggles can reduce feelings of shame and isolation, and it can provide accountability as you work toward your goal of abstaining.\n\nSetting Goals and Boundaries\n\nStart by setting clear, achievable goals for reducing pornography consumption. This could include gradually decreasing the frequency of use or eliminating certain types of content. Additionally, setting boundaries—such as using internet filters, limiting screen time, or avoiding certain websites—can help create a structure that supports your goals.\n\nSelf-Care Practices\n\nAs you begin to break the cycle, it’s important to replace old habits with healthier alternatives. Engaging in activities that promote relaxation, such as mindfulness, yoga, or meditation, can help you manage stress and reduce the urge to turn to pornography. Exercise is also a great way to boost mood and redirect your energy in a positive direction.",
        "While pornography may seem like a private or harmless indulgence, it can have significant repercussions on relationships and intimacy. In this article, we explore how porn can damage romantic partnerships and offer strategies for fostering healthy, real-world connections.\n\nDistorted Expectations\n\nPornography often portrays an unrealistic view of sex, setting expectations that are impossible to meet in real-life relationships. This can lead to dissatisfaction, as partners may feel they don’t measure up to the exaggerated standards portrayed in pornography. This dissatisfaction can cause tension and create a disconnect between partners.\n\nReduced Emotional Connection\n\nPornography consumption can also reduce emotional intimacy in relationships. When one or both partners are frequently turning to porn, it may signal a lack of emotional fulfillment within the relationship. Instead of seeking closeness, intimacy, and connection with a partner, one may retreat into the solitary world of pornography.\n\nTrust Issues\n\nIn relationships, trust is essential. If one partner secretly consumes pornography, it can lead to feelings of betrayal or secrecy. Even if the consumption is not inherently harmful, the act of hiding it can create feelings of distrust, further damaging the relationship.\n\nBuilding a Healthy Relationship\n\nTo foster a healthy relationship, open communication is key. Partners should feel comfortable discussing their boundaries, desires, and feelings. Intimacy can be nurtured through shared experiences, quality time together, and open dialogue about sexual expectations, allowing the relationship to grow on a deeper emotional level.",
        "Taking a break from pornography and masturbation can be a transformative experience. Known as a \"porn detox,\" this period of abstinence offers a chance to reset your habits and embark on a journey toward self-improvement and personal growth.\n\nReclaiming Control\n\nThe primary benefit of a porn detox is that it allows you to reclaim control over your own life. By removing the impulse to turn to pornography or masturbation, you free yourself from a cycle of dependency and regain agency over your actions. This can lead to increased confidence and a sense of empowerment.\n\nSelf-Discovery and Growth\n\nA detox provides an opportunity for self-reflection and growth. Without the constant distraction of pornography, you can focus on discovering new interests, hobbies, and personal goals. This period can help you reconnect with your true self and foster deeper connections with others.\n\nFinding Fulfillment Outside of Porn\n\nDuring the detox process, you may discover new sources of joy and fulfillment. Engaging in physical activities like sports, exercise, or creative hobbies can provide a natural and healthy way to release energy. Building strong, real-world relationships can also bring a sense of emotional satisfaction that pornography may have been masking.\n\nSetting Long-Term Goals\n\nA porn detox can be the first step toward setting and achieving long-term personal goals. Whether it’s improving your career, building healthier relationships, or cultivating new habits, the clarity and focus gained from removing pornography from your life can open up new possibilities for success."
    ]
    
    let goalsArr = [
        "You may feel more focused.",
        "Your energy levels are increasing.",
        "You might feel more motivated.",
        "Your self-control is improving.",
        "You may notice better sleep.",
        "You could experience reduced stress.",
        "Your mood is becoming more stable.",
        "You’re becoming more productive.",
        "Your confidence is growing.",
        "You might feel less anxious.",
        "Your overall health is improving.",
        "You’re building better habits.",
        "Your mental clarity is sharpening.",
        "You might feel more at peace.",
        "Your desire for self-improvement is strengthening.",
        "Your ability to concentrate is increasing.",
        "You may feel more optimistic.",
        "Your self-esteem is rising.",
        "You could feel more balanced emotionally.",
        "Your relationships may improve.",
        "You might have more mental energy.",
        "Your focus at work is improving.",
        "You could feel more in control.",
        "You’re becoming more resilient.",
        "Your physical health is getting better.",
        "You might experience more happiness.",
        "Your sense of well-being is growing.",
        "You may feel more empowered.",
        "Your mind is clearing up.",
        "You could feel more connected to others.",
        "Your stress levels are decreasing.",
        "You’re gaining more discipline.",
        "You may feel more in touch with your goals.",
        "Your sleep is becoming more restful.",
        "You might feel less distracted.",
        "Your emotional stability is improving.",
        "You could feel more self-assured.",
        "Your mindset is shifting positively.",
        "You may notice an increase in your energy.",
        "Your mental toughness is growing.",
        "You might feel more proud of yourself.",
        "Your productivity is on the rise.",
        "You could experience a greater sense of achievement.",
        "You’re improving your willpower.",
        "Your outlook on life is becoming brighter.",
        "You may feel less overwhelmed.",
        "Your thoughts are becoming clearer.",
        "You could experience more contentment.",
        "Your habits are shifting for the better.",
        "You may feel more grounded.",
        "Your sense of purpose is strengthening.",
        "You might feel less dependent on distractions.",
        "Your emotional resilience is increasing.",
        "You could feel more aligned with your values.",
        "Your self-discipline is becoming stronger.",
        "You may notice a positive shift in your attitude.",
        "Your decision-making is improving.",
        "You might feel more relaxed.",
        "Your sense of inner peace is expanding.",
        "You’re becoming more mindful.",
        "You may feel more in control of your desires.",
        "Your ability to stay calm under pressure is increasing.",
        "You might feel more grateful.",
        "Your perseverance is growing.",
        "You’re becoming more consistent.",
        "You may experience improved focus throughout the day.",
        "You could feel more connected to your emotions.",
        "Your mind is becoming sharper.",
        "You might feel more authentic.",
        "Your ability to delay gratification is improving.",
        "You’re becoming more self-aware.",
        "Your ability to stay disciplined is increasing.",
        "You may notice a better sense of clarity in life.",
        "Your desire for self-improvement is intensifying.",
        "You might feel more calm and centered.",
        "Your ability to set boundaries is strengthening.",
        "You may feel more proud of your progress.",
        "You could feel more connected to your true self.",
        "Your mental strength is increasing.",
        "You’re growing in patience.",
        "Your creativity is becoming more focused.",
        "You may feel more present in the moment.",
        "You’re developing a stronger sense of purpose.",
        "You might feel more grounded in your decisions.",
        "Your overall outlook on life is becoming more positive.",
        "You may notice a reduction in unwanted cravings.",
        "Your ability to stay focused on long-term goals is improving.",
        "You could feel more confident in social situations.",
        "Your capacity for self-control is strengthening.",
        "You might feel more peaceful in your thoughts.",
        "Your capacity for gratitude is growing.",
        "You may feel more connected to the world around you.",
        "Your strength of character is increasing.",
        "You could notice more clarity in your thinking.",
        "You’re becoming more comfortable in your own skin.",
        "You may experience more mental freedom.",
        "Your ability to manage emotions is growing.",
        "You might feel more balanced in your life.",
        "Your resilience to setbacks is improving.",
        "You’re strengthening your inner peace."
    ]
    
    @Published var streak: CGFloat = 0
    @Published var record: CGFloat = 0
    @Published var target: CGFloat = 0
    
    let today = Date()
    let calendar = Calendar.current
    
    @AppStorage("currentStreak") private var currentStreak: Double = 0
    @AppStorage("recordStreak") private var recordStreak: Double = 0
    @AppStorage("streakTarget") private var streakTarget: Double = 0
    @AppStorage("remainingTime") private var remainingTime: Double = 0
    @AppStorage("day") private var day = 1
    @AppStorage("month") private var month = 1
    @AppStorage("year") private var year = 1990
    
    func progress() -> CGFloat {
        if target > 0 {
            return CGFloat(streak/target)
        } else {
            return CGFloat(target)
        }
    }
    
    func streakUp() {
        withAnimation(.easeInOut(duration: 0.1)) {
            currentStreak += 1
            streak += 1
            remainingTime = Date().timeIntervalSince1970 + 24*60*60
        }
        
        if currentStreak > recordStreak {
            record = streak
            recordStreak = currentStreak
        }
    }
    
    func upgradeTarget(newTarget: Double) {
        target = newTarget
        streakTarget = newTarget
        day = calendar.component(.day, from: today)
        month = calendar.component(.month, from: today)
        year = calendar.component(.year, from: today)

    }
    
    func resetStreak() {
        streak = 0
        currentStreak = 0
        remainingTime = 0
    }
    
    func resetTimer() {
        remainingTime = 0
    }
    
    func returnData() {
        streak = currentStreak
        record = recordStreak
        target = streakTarget
    }
    
}

func hasRoundedCorners() -> Bool {

    let keyWindow = UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap { $0.windows }
        .first { $0.isKeyWindow }
    
    let safeAreaInsets = keyWindow?.safeAreaInsets ?? .zero
    return safeAreaInsets.top > 20 || safeAreaInsets.bottom > 0
}



