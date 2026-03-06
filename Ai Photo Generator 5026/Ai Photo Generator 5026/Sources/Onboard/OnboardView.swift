






import SwiftUI

struct OnboardView: View {
    @StateObject private var vm = OnboardViewModel()
    var body: some View {
        VStack {
            HStack {
                if vm.pages != .one {
                    Button {
                        vm.pages = vm.pages.back()
                    } label: {
                        Image(.obBack)
                    }
                }
                
                Spacer()
                
                if vm.pages != .three {
                    Button {
                        vm.pages = .three
                    } label: {
                        Text("Skip")
                            .font(.inTight(size: 16, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }

            }
            
            Spacer()
            
            VStack(spacing: 0) {
                vm.pages.title
                    .padding(.bottom)
                vm.pages.descr
                    .padding(.bottom, 24)
                
                Button {
                    if vm.pages != .three {
                        vm.pages = vm.pages.forword()
                    }
                } label: {
                    Text(vm.pages != .three ? "Сontinue": "Start")
                }

            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(vm.pages.img)
        .animation(.spring(duration: 0.2), value: vm.pages)
    }
}

#Preview {
    OnboardView()
}
