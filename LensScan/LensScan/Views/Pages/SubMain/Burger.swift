






import SwiftUI

struct Burger: View {
    
    private let firstStackImage = ["money-recive", "info-circle", "translate"]
    private let firstStackTitle = ["Restore Membership", "Help", "Change language"]
    
    private let thirdStackImage = ["shield-security", "note"]
    private let thirdStackTitle = ["Privacy Policy", "Terms Of Use"]
    
    private let languages = ["en", "de", "ru", "es", "fr"]
    @State private var selectedLanguage = String.lang
    
    @State private var isLang = false
    @Binding var isBurger: Bool
    @Binding var isBurgerSlide: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                
                Image(systemName: "xmark")
                    .foregroundStyle(.accent)
                    .font(.system(size: 18, weight: .medium))
                    .onTapGesture {
                        withAnimation(.spring(duration: 0.2)) {
                            isBurgerSlide = false
                        }
                        
                        DispatchQueue.main.asyncAfter(deadline: .now()+0.2) {
                            withAnimation(.spring(duration: 0.1)) {
                                isBurger = false
                            }
                        }
                    }
                
                Spacer()
                
                Text("Settings".changeLocale())
                    .font(.system(size: 20, weight: .semibold))
                
                Spacer()
            }
            .padding(.bottom, 31)
            .padding(.top, .screen.height/8.52)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("General".changeLocale())
                        .font(.system(size: 18, weight: .semibold))
                        .padding(.bottom, 24)
                    
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(0..<firstStackImage.count, id: \.self) { index in
                            HStack(spacing: 14) {
                                Image(firstStackImage[index])
                                Text(firstStackTitle[index].changeLocale())
                                    .font(.system(size: 16))
                                
                                if firstStackImage[index] == "translate" {
                                    Text(selectedLanguage.uppercased())
                                        .font(.system(size: 12, weight: .medium))
                                        .padding(.leading, -2)
                                        .opacity(0.5)
                                    
                                    Spacer()
                                    
                                    Image("Alt Arrow Up")
                                        .rotationEffect(.degrees(isLang ? -180: 0))
                                    
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if firstStackImage[index] == "translate" {
                                    withAnimation(.spring(duration: 0.2)) {
                                        isLang.toggle()
                                    }
                                }
                            }
                        }
                    }
                    .padding(.bottom, 30)
                    
                    if isLang {
                        VStack(spacing: 27) {
                            ForEach(languages, id: \.self) { item in
                                HStack {
                                    text(item)
                                        .font(.system(size: 16))
                                        .padding(.leading, 39)
                                    
                                    Spacer()
                                    
                                    Image(systemName: selectedLanguage == item ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 20))
                                        .foregroundColor(selectedLanguage == item ? Color.accent : .gray)
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    withAnimation(.spring(duration: 0.2)) {
                                        selectedLanguage = item
                                    }
                                    String.lang = item
                                    UserDefaults.standard.set([item], forKey: "AppleLanguages")
                                }
                            }
                        }
                        .padding(.bottom, 30)
                    }
                    
                    Divider()
                        .padding(.bottom, 30)
                    
                    Text("Social".changeLocale())
                        .font(.system(size: 18, weight: .semibold))
                        .padding(.bottom, 24)
                    
                    HStack(spacing: 14) {
                        Image("Share")
                        Text("Share app".changeLocale())
                            .font(.system(size: 16))
                    }
                    .padding(.bottom, 30)
                    .onTapGesture {
                        shareApp()
                    }
                    
                    Divider()
                        .padding(.bottom, 30)
                    
                    Text("Legal".changeLocale())
                        .font(.system(size: 18, weight: .semibold))
                        .padding(.bottom, 24)
                    
                    VStack(spacing: 14) {
                        ForEach(0..<thirdStackImage.count, id: \.self) { index in
                            HStack(spacing: 14) {
                                Image(thirdStackImage[index])
                                Text(thirdStackTitle[index].changeLocale())
                                    .font(.system(size: 16))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .onTapGesture {
                                if thirdStackTitle[index] == "Privacy Policy" {
                                    if let url = URL(string: "") {
                                        UIApplication.shared.open(url)
                                    }
                                } else if thirdStackTitle[index] == "Terms Of Use" {
                                    if let url = URL(string: "") {
                                        UIApplication.shared.open(url)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            
        }
        .foregroundStyle(.lensFG)
        .padding(.horizontal, 18)
        .frame(width: .screen.width/1.31, alignment: .topLeading)
        .frame(maxWidth: .screen.width-36, maxHeight: .infinity, alignment: .topLeading)
    }
}

#Preview {
    MainPage()
}

extension Burger {
    func text(_ text: String) -> some View {
        switch text {
        case "en":
            Text("English".changeLocale())
        case "de":
            Text("German".changeLocale())
        case "ru":
            Text("Russian".changeLocale())
        case "es":
            Text("Spanish".changeLocale())
        case "fr":
            Text("French".changeLocale())
        default:
            Text("English".changeLocale())
        
            
        }
    }
    
    func shareApp() {
            
            if let url = URL(string: "https://apps.apple.com/app/idYOUR_APP_ID") {
                
                let activityViewController = UIActivityViewController(
                    activityItems: [url],
                    applicationActivities: nil
                )
                
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let rootViewController = windowScene.windows.first?.rootViewController {
                    rootViewController.present(activityViewController, animated: true, completion: nil)
                }
            }
        }
}
