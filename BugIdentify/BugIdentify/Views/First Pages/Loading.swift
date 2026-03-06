
import SwiftUI

struct Loading: View {
    @State private var progress: Double = 0
    @Binding var show: Bool
    var body: some View {
        VStack {
            Spacer()
            Image("loadingIcon")
            Spacer()
            RoundedRectangle(cornerRadius: 100)
                .frame(width: .size.width/2.24, height: 6)
                .foregroundStyle(.white.opacity(0.52))
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 100)
                        .frame(width: .size.width/2.24*progress, height: 6)
                        .foregroundStyle(Color(red: 0.16, green: 0.82, blue: 0.18))
                }
        }
        .onAppear {
            loading()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 0.91, green: 1, blue: 0.65), location: 0.00),
                    Gradient.Stop(color: Color(red: 0.88, green: 0.96, blue: 0.81), location: 0.59),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
        )
    }
    
    func loading() {
        Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { timer in
            if progress < 1 {
                progress+=0.01
            } else {
                show = false
                timer.invalidate()
            }
        }
    }
}




