






import SwiftUI

struct ContentView: View {
    
    @AppStorage("onboard") private var isOnboardShowen = false
    @AppStorage("paywall") private var isPaywall = false
    @AppStorage("mainPage") private var isMainPage = true
    @State private var isLoading = true
    @StateObject private var appProperties = AppProperties.shared
    let colors = AppColors()
    
    var body: some View {
        ZStack {
            if isMainPage {
                MainPageView()
                
            }
            
            if isPaywall {
                PaywallView()
                
            }
            if !isOnboardShowen {
                OnboardView()
                
            }
            
            if isLoading {
                LoadingPageView(isLoading: $isLoading)
                
            }

            
        }
        .onAppear {
            String.lang = Locale.current.languageCode ?? "en"
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colors.mainBGColor)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
