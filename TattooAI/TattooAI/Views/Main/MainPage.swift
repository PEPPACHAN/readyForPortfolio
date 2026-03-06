






import SwiftUI

struct MainPage: View {
    @AppStorage("isFirstAppear") private var isFirstAppear = true
    private let screen = UIScreen.main.bounds
    @State private var selectedPage: Pages = .main
    @State private var isSettingsShow = false
    @State private var isPaywall = false
    @State private var isLoading = false
    @State private var isImageGenerated = false
    @State private var prompt = ""
    
    var body: some View {
        ZStack {
            
            switch selectedPage {
            case .main:
                Generation(prompt: $prompt, isLoading: $isLoading)
            case .edit:
                Edit()
            }
            
            Text("TAttoo.AI")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(selectedPage == .main ? .white: .black)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .trailing) {
                    Image(selectedPage == .main ? "settings": "settings-black")
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isSettingsShow = true
                            }
                        }
                }
                .padding(.horizontal, 25)
                .position(x: screen.midX, y: Int(screen.height) != 667 ? 70: 30)
            
            HStack {
                VStack(spacing: 2) {
                    Image("pencil")
                        .padding(8)
                        .background(selectedPage == .main ? Color(red: 0.55, green: 0.3, blue: 0.98): Color(red: 0.3, green: 0.3, blue: 0.3))
                        .clipShape(Circle())
                    Text("AI Create")
                }
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedPage = .main
                    }
                }
                
                Spacer()
                
                VStack(spacing: 2) {
                    Image("brush")
                        .padding(8)
                        .background(selectedPage == .edit ? Color(red: 0.55, green: 0.3, blue: 0.98): Color(red: 0.3, green: 0.3, blue: 0.3))
                        .clipShape(Circle())
                    Text("AI Tools")
                }
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedPage = .edit
                    }
                }
                
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: screen.width/2)
            .padding(.vertical, 12)
            .padding(.horizontal, 32)
            .background(Color(red: 0.16, green: 0.16, blue: 0.17))
            .cornerRadius(50)
            .position(x: screen.width/2, y: screen.maxY/1.1)

            if isSettingsShow {
                Rectangle()
                    .frame(width: screen.width, height: screen.height)
                    .foregroundStyle(.black.opacity(0.6))
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isSettingsShow = false
                        }
                    }
                    .overlay {
                        Settings(isPaywall: $isPaywall, isSettingsShow: $isSettingsShow)
                            .offset(x: !isSettingsShow ? screen.width: screen.width/6)
                    }
                    .transition(.move(edge: .trailing))
                
            }
            
            if isPaywall {
                Paywall(isPaywall: $isPaywall)
                    .transition(.opacity)
            }
            
            if isLoading {
                LoadingView(isLoading: $isLoading, isImageGenerated: $isImageGenerated)
                    .frame(width: screen.width, height: screen.height)
                    .background(Color(red: 0.09, green: 0.09, blue: 0.1))
                    .transition(.opacity)
            }
            
        }
        .fullScreenCover(isPresented: $isImageGenerated) {
            GeneratedImage(isImageGenerated: $isImageGenerated, prompt: $prompt, isLoading: $isLoading)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .leading)
                ))
        }
    }
}

extension MainPage {
    enum Pages {
        case main
        case edit
    }
    
}

#Preview {
    MainPage()
}
