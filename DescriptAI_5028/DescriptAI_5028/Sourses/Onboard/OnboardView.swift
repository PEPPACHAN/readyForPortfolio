






import SwiftUI
import StoreKit

struct OnboardView: View {
    @StateObject private var vm = OnboardViewModel()
    @EnvironmentObject private var pageManager: PageManager
    
    var body: some View {
        ZStack {
            let size = UIScreen.main.bounds
            vm.onbPage.img

                .frame(maxWidth: size.width, maxHeight: size.height, alignment: .top)
                .ignoresSafeArea()
                .padding(.horizontal, vm.isLastPage ? 0: 37)
                .padding(.top, vm.isLastPage ? 0: 70)
            
            VStack {
                Spacer()
                
                VStack(spacing: 16) {
                    
                    HStack(spacing: 8) {
                        ForEach(0..<4, id: \.self) { index in
                            RoundedRectangle(cornerRadius: 24)
                                .frame(width: index == vm.currentPageIndex ? 24: 4, height: 4)
                                .foregroundStyle(index == vm.currentPageIndex ? Color.accentColor : Color.gray.opacity(0.3))
                        }
                    }
                    .padding(.vertical)
                    
                    vm.onbPage.title
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    vm.onbPage.descr
                        .font(.system(size: 16))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    Button {
                        if vm.isLastPage {
                            pageManager.selectedPage = .paywall
                        } else if vm.onbPage == .third {
                            requestReview()
                            withAnimation(.easeInOut(duration: 0.3)) {
                                vm.nextPage()
                            }
                        } else {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                vm.nextPage()
                            }
                        }
                    } label: {
                        Text(vm.isLastPage ? "Continue" : "Continue")
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.accentColor)
                            .cornerRadius(24)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    
                }
                .background(
                    Color.white
                        .clipShape(
                            .rect(
                                cornerRadii: RectangleCornerRadii(
                                    topLeading: 40,
                                    bottomLeading: 0,
                                    bottomTrailing: 0,
                                    topTrailing: 40)
                            )
                        )
                        .ignoresSafeArea()
                        .shadow(color: .black.opacity(0.06), radius: 14, x: 0, y: -1)
                )
            }
        }
        .background(Color.circleBG)
    }
    
    private func requestReview() {

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#Preview {
    OnboardView()
        .environmentObject(PageManager())
}
