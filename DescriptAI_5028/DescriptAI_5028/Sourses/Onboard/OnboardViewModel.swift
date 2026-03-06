






import SwiftUI


final class OnboardViewModel: ObservableObject {
    
    @Published var onbPage: OnboardPages = .first
    
    var currentPageIndex: Int {
        switch onbPage {
        case .first: return 0
        case .second: return 1
        case .third: return 2
        case .fourth: return 3
        }
    }
    
    var isLastPage: Bool {
        onbPage == .fourth
    }
    
    func nextPage() {
        switch onbPage {
        case .first:
            onbPage = .second
        case .second:
            onbPage = .third
        case .third:
            onbPage = .fourth
        case .fourth:
            break
        }
    }
    
    enum OnboardPages {
        case first
        case second
        case third
        case fourth
        
        var title: some View {
            switch self {
            case .first:
                return Text("Instant audio & video\n")
                    .foregroundStyle(.black)
                    .font(.helvNeu(size: 28))
                + Text(" transcription")
                    .foregroundStyle(.accent)
                    .font(.helvNeu(size: 28))
            case .second:
                return Text("Make")
                    .foregroundStyle(.accent)
                    .font(.helvNeu(size: 28))
                + Text(" your audio & video\nsound better")
                    .foregroundStyle(.black)
                    .font(.helvNeu(size: 28))
            case .third:
                return Text("Edit")
                    .foregroundStyle(.accent)
                    .font(.helvNeu(size: 28))
                + Text(" transcripts\neffortlessly")
                    .foregroundStyle(.black)
                    .font(.helvNeu(size: 28))
            case .fourth:
                return Text("Trusted")
                    .foregroundStyle(.accent)
                    .font(.helvNeu(size: 28))
                + Text(" by thousands\nof creators")
                    .foregroundStyle(.black)
                    .font(.helvNeu(size: 28))
            }
        }
        
        var descr: some View {
            switch self {
            case .first: return Text("Accurate transcripts in seconds — just upload your file.").foregroundStyle(.black.opacity(0.7))
            case .second: return Text("Reduce background noise, smooth speech, and boost audio clarity in one tap.").foregroundStyle(.black.opacity(0.7))
            case .third: return Text("Fine-tune any converted text to correct mistakes or add your own details.").foregroundStyle(.black.opacity(0.7))
            case .fourth: return Text("People worldwide use our tools to transcribe faster and enhance audio easily.").foregroundStyle(.black.opacity(0.7))
            }
        }
        
        var img: Image {
            switch self {
            case .first: return Image(.onb1)
            case .second: return Image(.onb2)
            case .third: return Image(.onb3)
            case .fourth: return Image(.onb4)
            }
        }
    }
}
