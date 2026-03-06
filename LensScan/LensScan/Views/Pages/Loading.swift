






import SwiftUI

struct Loading: View {
    @Binding var isLoading: Bool
    @State private var progress = 0.0
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            Image("icon")
                .resizable()
                .frame(width: 128, height: 128)
                .cornerRadius(30)
                .shadow(color: Color(red: 0.61, green: 0.61, blue: 0.61).opacity(0.25), radius: 10.24, x: 0, y: 0)
                .padding(.bottom, 22)
            Text("LensScan")
                .font(.system(size: 18, weight: .bold))
            
            Spacer()
            Text("Loading...")
                .padding(.bottom, 25)
            RoundedRectangle(cornerRadius: 9)
                .foregroundStyle(.white)
                .frame(width: .screen.width/1.27, height: 8.6)
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 9)
                        .foregroundStyle(.accent)
                        .frame(width: .screen.width/1.27*progress, height: 8.6)
                }
                .padding(.bottom, 50)
        }
        .frame(width: .screen.width, height: .screen.height)
        .background(Color.BG)
        .onAppear {
            loadingProgress()
        }
    }
}

extension Loading {
    func loadingProgress() {
        Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { timer in
            if progress < 1 {
                progress += 0.01
            } else {
                timer.invalidate()
                isLoading = false
            }
        }
    }
}

#Preview {

}
