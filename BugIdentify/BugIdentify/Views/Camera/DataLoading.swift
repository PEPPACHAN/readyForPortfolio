
import SwiftUI

struct DataLoading: View {
    @State private var progress: Double = 0
    @Binding var error: Bool
    var body: some View {
        if !error {
            HStack(spacing: 12.66) {
                Image("loading")
                    .rotationEffect(.degrees(180*progress))
                    .onAppear {
                        Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { timer in
                            progress += 0.01
                        }
                    }
                
                Text("Loading..".translate())
                    .font(.geologica(size: 18))
                    .foregroundStyle(.black.opacity(0.54))
            }
            .frame(width: .size.width, height: .size.height/2)
        } else {
            VStack {
                Button("restart") { error = false }
            }
            .font(.geologica(size: 18))
            .frame(width: .size.width, height: .size.height/2)
        }
    }
}
