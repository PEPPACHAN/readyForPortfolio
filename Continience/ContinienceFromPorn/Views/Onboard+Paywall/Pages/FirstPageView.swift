






import SwiftUI

struct FirstPageView: View {
    var body: some View {
        VStack {
            Image("onboard1")
                .aspectRatio(contentMode: .fit)
                .padding(.top, 60.41)
                .padding(.horizontal, 16)
            Spacer()
        }
    }
}

#Preview {
    OnboardView()
}
