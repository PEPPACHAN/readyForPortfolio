






import SwiftUI

struct LoaderView: View {
    @State var isAnimating = false
       private let count: Int = 8
       private let size: CGFloat = 25
    private let radius: CGFloat = 50.0
    var body: some View {
        ZStack {
                    ForEach(0..<count) { i in
                        BeesAndBomb(radius: radius,
                                    size: size,
                                    index: i,
                                    rotation: Double(360/count * i))
                    }
                }
                .rotationEffect(.degrees(isAnimating ? -360 : 0))
                .onAppear() {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(Animation.linear(duration: 18.0)
                                        .repeatForever(autoreverses: false)) {
                            isAnimating.toggle()
                        }
                    }
                }
            }
}

#Preview {
    LoaderView()
}
