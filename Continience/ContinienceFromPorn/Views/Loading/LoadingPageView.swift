






import SwiftUI

struct LoadingPageView: View {
    let colors = AppColors()
    @Binding var isLoading: Bool
    @State private var progress: Double = 0
    
    var body: some View {
        VStack{
            VStack {
                ZStack {
                    Circle()
                        .stroke(colors.mainObjectBG, lineWidth: 5.45)
                        .frame(width: 127, height: 127)
                    

                    Circle()
                        .trim(from: 0.0, to: progress / 100)
                        .stroke(
                            AngularGradient(
                                gradient: Gradient(colors: [colors.accentColor]),
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 127, height: 127)
                        .animation(.easeInOut(duration: 0.2), value: progress)
                        .shadow(color: colors.accentColor, radius: 8.01)
                    

                    Text("\(Int(progress))%")
                        .foregroundStyle(.white)
                        .font(.custom("ActayWide-Bold", size: 31.97))
                }
                .padding()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colors.mainBGColor)
        .onAppear{
            startLoading()
        }
    }
}

extension LoadingPageView {
    func startLoading() {

        Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { timer in
            progress += 1
            if progress >= 100 {
                timer.invalidate()
                withAnimation {
                    isLoading = false
                }
            }
        }
    }
    
}

#Preview {
    ContentView()
}
