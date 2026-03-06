






import SwiftUI
import StoreKit

struct RateUsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 0) {

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16))
                        .foregroundColor(.black)
                        .frame(width: 44, height: 52)
                        .background(Color.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .padding(.leading)
                        .padding(.bottom)
                }
                
                Spacer()
                
                Text("Rate us")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.black)
                
                Spacer()
                

                Color.clear
                    .frame(width: 44, height: 52)
            }
            .background(Color.white
                .clipShape(.rect(cornerRadii: .init(topLeading: 0, bottomLeading: 40, bottomTrailing: 40, topTrailing: 0)))
                .ignoresSafeArea())
            .padding(.bottom, 4)
            

            VStack(spacing: 0) {
                Spacer()
                

                Image(.heart)
                    .padding(.bottom, 40)
                

                Text("Enjoying the app?")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.black)
                    .padding(.bottom)
                

                Text("Let us know what you think — it only takes a moment.")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Spacer()
                

                HStack(spacing: 12) {

                    Button {
                        dismiss()
                    } label: {
                        Text("Not now")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.durationFG)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.circleBG)
                            .cornerRadius(24)
                    }
                    

                    Button {
                        requestReview()
                    } label: {
                        Text("Rate now")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.accentColor)
                            .cornerRadius(24)
                    }
                }
                .padding(.horizontal, 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white
                .clipShape(.rect(cornerRadii: .init(topLeading: 40, bottomLeading: 0, bottomTrailing: 0, topTrailing: 40)))
                .ignoresSafeArea())
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.circleBG)
    }
    
    private func requestReview() {

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            dismiss()
        }
    }
}


#Preview {
    RateUsView()
        .environmentObject(PageManager())
}

