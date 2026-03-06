







import SwiftUI

struct BeesAndBomb: View {
    @State var radius: CGFloat
    @State var size: CGFloat
    @State var isAnimating: Bool = false
    @State var index: Int
    @State var rotation: Double
    private let color = Color.accentColor
    
    var body: some View {
        ZStack {
            Circle()
                .frame(width: size)
                .scaleEffect(isAnimating ? 1 :  0.5)
                .offset(y: radius)
                .foregroundColor(color)
                .rotationEffect(.degrees(rotation))
                .opacity(isAnimating ? 1 : 0.5)
        }.onAppear() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                animate()
                Timer.scheduledTimer(withTimeInterval: 0.60, repeats: true) { _ in
                    animate()
                }
            }
        }
    }
    
    func animate() {
        withAnimation(Animation
                        .linear(duration: 0.3)
                        .delay(0.09*Double(index))) {
            isAnimating.toggle()
        }
    }
}
