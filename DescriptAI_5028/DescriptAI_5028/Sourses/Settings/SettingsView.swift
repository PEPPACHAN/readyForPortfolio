






import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var pageManager: PageManager
    @State private var isShare = false
    @State private var url: URL?
    @State private var isWeb = false
    
    var appVersion: String {
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            return "\(version)"
        }
        return "1.0"
    }
    
    var body: some View {
        VStack(spacing: 0) {

            Text("Settings")
                .font(.helvNeu(size: 32))
                .foregroundColor(.black)
                .padding(.top, 16)
                .padding(.bottom, 32)
            

            VStack(spacing: 8) {
                SettingsRow(
                    title: "Upgrade to Pro",
                    icon: .crown,
                    action: {
                        pageManager.selectedPage = .paywall
                    }
                )
                
                SettingsRow(
                    title: "User agreement",
                    icon: .documentText,
                    action: {
                        url = URL(string: "https://example.com/terms")
                    }
                )
                
                SettingsRow(
                    title: "Privacy policy",
                    icon: .shield,
                    action: {
                        url = URL(string: "https://example.com/privacy")
                    }
                )
                
                SettingsRow(
                    title: "Rate the app",
                    icon: .star,
                    action: {
                        if let url = URL(string: "https://apps.apple.com/app/idYOUR_APP_ID") {
                            UIApplication.shared.open(url)
                        }

                    }
                )
                
                SettingsRow(
                    title: "Share the app",
                    icon: .export,
                    action: {
                        isShare = true
                    }
                )
            }
            .padding(.horizontal, 20)
            .padding(.bottom)
            

            Text("Application version: \(appVersion)")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .padding(.bottom, 100)
            
            Spacer()
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .onChange(of: url) {
            if let _ = url {
                isWeb = true
            }
        }
        .sheet(isPresented: $isShare) {
            ShareSheet(activityItems: ["https://apps.apple.com/app/idYOUR_APP_ID"])
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $isWeb) {
            WebView(url: url)
        }
    }
}

struct SettingsRow: View {
    let title: String
    let icon: ImageResource
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {

                Image(icon)
                    .frame(width: 44, height: 44)
                    .background(Color.circleBG)
                    .clipShape(.circle)
                

                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
                
                Spacer()
                

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
                    .padding(.trailing, 12)
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1.25)
                    )
            )
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(PageManager())
}
