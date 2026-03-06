






import SwiftUI


final class OnboardViewModel: ObservableObject {
    @Published var pages: OnboardPages = .one
}

enum OnboardPages {
    case one
    case two
    case three
    
    var img: Image {
        switch self {
        case .one:
            return Image(.onboarding1)
        case .two:
            return Image(.onboarding2)
        case .three:
            return Image(.onboarding3)
        }
    }
    
    var title: some View {
        switch self {
        case .one:
            return Text("Welcome to App")
                    .font(.inTight(size: 26, weight: .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
        case .two:
            return Text("Transform your photo using effects")
                .font(.inTight(size: 26, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        case .three:
            return Text("Go viral with new trends")
                .font(.inTight(size: 26, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
    }
    
    var descr: some View {
        switch self {
        case .one:
            return Text("Generate unique images and videos in seconds using a neural network")
                .font(.inTight(size: 16, weight: .medium))
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        case .two:
            return Text("Turn ordinary moments into unique digital art in one tap")
                .font(.inTight(size: 16, weight: .medium))
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        case .three:
            return Text("Get noticed with trending effects every day.")
                .font(.inTight(size: 16, weight: .medium))
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }
    
    func forword() -> OnboardPages {
        switch self {
        case .one:
            return OnboardPages.two
        case .two:
            return OnboardPages.three
        case .three:
            return OnboardPages.three
        }
    }
    
    func back() -> OnboardPages {
        switch self {
        case .one:
            return OnboardPages.one
        case .two:
            return OnboardPages.one
        case .three:
            return OnboardPages.two
        }
    }
    
}
