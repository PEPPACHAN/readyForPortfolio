






import SwiftUI


struct LoadingView: View {
    @State private var progress: CGFloat = 0
    @State private var percentage: Int = 0
    @State private var isAnimating = false
    @Binding var isLoading: Bool
    @Binding var isImageGenerated: Bool

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    Color(red: 0.25, green: 0.02, blue: 0.68),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 150, height: 150)
                .animation(.linear(duration: 2.5), value: progress)

            Text("\(percentage)%")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
        .onAppear {
            startLoading()
        }
    }
}

extension LoadingView {
    private func startLoading() {
        withAnimation(.linear(duration: 1.5)) {
            progress = 1
        }
        Timer.scheduledTimer(withTimeInterval: 0.025, repeats: true) { timer in
            if percentage < 100 {
                percentage += 1
            } else {
                timer.invalidate()
                withAnimation(.easeInOut(duration: 0.2)) {
                    isLoading = false
                    isImageGenerated = true
                }
            }
        }
    }
}
