






import SwiftUI
import StoreKit

struct GirlsDetail: View {
    var modelName: String = ""
    var model: String = ""
    @AppStorage("remainingTime") private var remainingTime: Double = 0
    @AppStorage("clickAmount") private var clickAmount: Int = 3
    @AppStorage("paywall") private var isPaywall = false
    @AppStorage("cooldown") private var cooldown: Double = 0
    @AppStorage("visitAmount") private var visitAmount = 0
    @State private var isTimerActive: Bool = false
    @Environment(\.presentationMode) var presentationMode
    @State private var isFirstPlaying = true
    @State private var isPlaying = false
    @State private var isInfo = false
    @State private var videoURL: URL?
    @State private var categories: [String] = []
    @State private var showLoadingMessage = false
    
    private let colors = AppColors()
    private let reactions = ["positive_reaction", "off_reaction"]
    @StateObject private var api = APIService.shared
    @StateObject private var appProperties = AppProperties()
    @StateObject private var purchaseManager = PurchaseManager.shared
    @StateObject private var videoLoadingManager = VideoLoadingManager.shared
    private let screen = UIScreen.main.bounds
    private let impact = UIImpactFeedbackGenerator(style: .light)
    
    var body: some View {
        ZStack {
            
            if isInfo {
                Color.black.opacity(0.39)
                    .frame(width: screen.width, height: screen.height)
                    .ignoresSafeArea()
                
            }
            
            VStack {
                HStack {
                    Button(action: {
                        impact.impactOccurred()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Circle()
                            .frame(width: 43)
                            .foregroundStyle(colors.checkmarkCircleBG)
                            .overlay {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 43, height: 43)
                                    .background(Color.gray)
                                    .background(.ultraThinMaterial)
                                    .clipShape(Circle())
                            }
                    }
                    
                    Spacer()
                    
                    Text(modelName.changeLocale(lang: .lang))
                        .font(.custom("ActayWide-bold", size: 20))
                        .foregroundStyle(.white)
                        .frame(height: 43)
                        .padding(.horizontal, 25)
                        .background(Color.gray)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                    
                    Spacer()
                    
                    Button(action: {

                            impact.impactOccurred()
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isInfo.toggle()
                                print("isinfo")
                            }

                    }) {
                        Text("i")
                            .font(.system(size: 20))
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(width: 43, height: 43)
                            .background(Color.gray)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    
                }
                .padding(.horizontal, 21)
                Spacer()
            }
            .padding(.top, 60)
            

            if model == "model1" {

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: -screen.width/5, y: -screen.height/20)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model1Part.left_hand)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/4.5, y: -screen.height/20)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model1Part.right_hand)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/21, y: screen.height/4.5)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model1Part.right_leg)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: -screen.width/14, y: screen.height/3)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model1Part.left_leg)
                    }
                
            } else if model == "model2" {

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/40, y: -screen.height/3.5)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model2Part.face)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/40, y: -screen.height/4.7)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model2Part.neck)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: -screen.width/9, y: -screen.height/20)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model2Part.left_hand)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/8, y: -screen.height/20)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model2Part.right_hand)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/40, y: -screen.height/6.5)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model2Part.chest)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(y: screen.height/25)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model2Part.pusy)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/28, y: screen.height/4.5)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model2Part.right_leg)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: -screen.width/14, y: screen.height/3.5)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model2Part.left_leg)
                    }
                
            } else if model == "model3" {

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(y: -screen.height/15)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model3Part.belly)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: -screen.width/6, y: -screen.height/16)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model3Part.left_hand)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/4, y: -screen.height/9)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model3Part.right_hand)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(
y: -screen.height/6.5)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model3Part.chest)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/40)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model3Part.pusy)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/33, y: screen.height/3.5)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model3Part.right_leg)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.white.opacity(0.01))
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/12, y: screen.height/9)
                    .offset(y: 60)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model3Part.left_leg)
                    }
                

                Circle()
                    .contentShape(Circle())
                    .foregroundStyle(.clear)
                    .overlay {
                        Circle()
                            .stroke(isInfo ? Color.white: Color.clear, lineWidth: 3)
                    }
                    .frame(width: 31, height: 31)
                    .padding(5)
                    .offset(x: screen.width/8, y: -screen.height/5.6)
                    .offset(y: screen.width/6.55)
                    .onTapGesture {
                        handleVideoTap(model: model, category: APIService.Model3Part.right_shoulder)
                    }
                
            }
            
            if showLoadingMessage {
                VStack {
                    Spacer()
                    Text("Wait a bit, I'm not ready yet, try again in a few seconds..".changeLocale(lang: .lang))
                        .font(.custom("Kolobov Lineyka", size: 16))
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(18)
                        .padding(.bottom, 50)
                        .padding(.horizontal, 45)
                }
            }
        }
        .onChange(of: visitAmount) { _ in
            if visitAmount == 2 || visitAmount == 5 {
                requestReview()
            }
        }
        .onAppear {
            visitAmount += 1
            

            for otherModel in ["model1", "model2", "model3"] where otherModel != model {
                videoLoadingManager.cancelLoadingForModel(otherModel)
            }
            

            api.getCategories(model: model) { result in
                switch result {
                case .success(let categories):
                    self.categories = categories
                    api.vidCount = api.videosCount(model: model)
                    api.loadVideosFromDocs(model: model)
                case .failure(let error):
                    print(error.localizedDescription)
                }
            }
        }
        .onDisappear {

            videoLoadingManager.startLoadingVideos()
        }
        .onChange(of: showLoadingMessage) { newValue in
            if newValue {
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    showLoadingMessage = false
                }
            }
        }
        .frame(width: screen.width, height: screen.height)
        .padding(.top, 8)
        .background {
            
            if let url = Bundle.main.url(forResource: "\(model) Waiting", withExtension: "mp4") {
                VideoPlayerView(videoURL: url, isPlaying: $isFirstPlaying)
                    .rotationEffect(.degrees(-90))
                    .frame(width: screen.height, height: screen.width)
                    .aspectRatio(contentMode: .fill)
                    .ignoresSafeArea()
                
            }
            
            if isPlaying {
                if let url = videoURL {
                    VideoPlayerView(videoURL: url, isPlaying: $isPlaying)
                        .rotationEffect(.degrees(-90))
                        .frame(width: screen.height, height: screen.width)
                        .aspectRatio(contentMode: .fill)
                        .ignoresSafeArea()
                        .onAppear {
                            print("vidURL:",videoURL)
                        }
                    
                } else {
                    
                }
            }
            
        }
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
        
    }
}

extension GirlsDetail {
    func requestReview() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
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
    
    func progress() -> CGFloat {
        guard !categories.isEmpty else { return 0 }
        return CGFloat(api.vidCount) / CGFloat(categories.count)
    }
    
    private func showLoadingMessageIfNeeded() {
        showLoadingMessage = true
    }
    
    private func handleVideoTap<T>(model: String, category: T, isPremium: Bool = false) {
        if !isPlaying {
            let videoName: String?
            
            switch model {
            case "model1":
                if let cat = category as? APIService.Model1Part {
                    videoName = api.videos1[cat]?.randomElement()
                } else {
                    videoName = nil
                }
            case "model2":
                if let cat = category as? APIService.Model2Part {
                    videoName = api.videos2[cat]?.randomElement()
                } else {
                    videoName = nil
                }
            case "model3":
                if let cat = category as? APIService.Model3Part {
                    videoName = api.videos3[cat]?.randomElement()
                } else {
                    videoName = nil
                }
            default:
                videoName = nil
            }
            
            if let name = videoName {
                let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
                let modelPath = "\(documentsPath)/\(model)"
                let videoPath = "\(modelPath)/\(name)"
                
                if ( purchaseManager.hasUnlockedPro()) || (model == "model1" && clickAmount > 0) {
                    impact.impactOccurred()
                    videoURL = URL(fileURLWithPath: videoPath)
                    if !isPremium {
                        clickAmount -= 1
                    }
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isPlaying = true
                    }
                } else {
                    isPaywall = true
                }
            } else {
                showLoadingMessageIfNeeded()
            }
        }
    }
}

#Preview {
    ContentView()
}
