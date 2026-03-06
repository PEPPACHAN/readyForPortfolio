






import SwiftUI
import StoreKit

struct Settings: View {
    
    @AppStorage("paywall") private var isPaywall = false
    @Environment(\.presentationMode) var presentationMode
    let colors = AppColors()
    let screen = UIScreen.main.bounds
    @AppStorage("notification") private var isNotification = false
    @State private var isLanguage = false
    @State private var selectedLanguage = ""
    @StateObject private var purchaseManager = PurchaseManager()
    private let languagesArray = ["en", "de", "ru", "fr", "it", "es"]
    private let impact = UIImpactFeedbackGenerator(style: .light)
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                if !purchaseManager.hasUnlockedPro() {
                    Image("plate")
                        .resizable()
                        .frame(maxWidth: .infinity)
                        .aspectRatio(contentMode: .fit)
                        .overlay(alignment: .leading, content: {
                            VStack(alignment: .leading, spacing: 0, content: {
                                
                                Text("Get Premium".changeLocale(lang: .lang))
                                    .font(.custom("Kolobov Lineyka", size: 19.51))
                                    .foregroundStyle(.white)
                                    .frame(width: .infinity)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                    .padding(.bottom, 3.64)
                                    .padding(.top, 19.36)
                                
                                Text("get everything from the application".changeLocale(lang: .lang))
                                    .font(.custom("Kolobov Lineyka", size: 13.25))
                                    .foregroundStyle(.white.opacity(0.41))

                                    .padding(.trailing, screen.width/2)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                    .minimumScaleFactor(0.7)
                                    .frame(height: 30)
                                    .padding(.bottom, 12)
                                
                                Text("Read".changeLocale(lang: .lang))
                                    .font(.custom("Kolobov Lineyka", size: 16))
                                    .foregroundStyle(.black)
                                    .frame(width: 124, height: 43)
                                    .background(Color.white)
                                    .cornerRadius(100)
                                    .padding(.bottom, 16)
                                
                            })
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 20)
                        })
                        .padding(.top, 10)
                        .padding(.bottom, 28)
                        .onTapGesture {
                            impact.impactOccurred()
                            Task {
                                do {
                                    try await purchaseManager.loadProducts(paywall: .paywall)
                                    isPaywall = true
                                } catch {
                                    print("Cannot load paywall main page")
                                }
                            }
                        }
                }
                
                ScrollView {
                    VStack(spacing: 8) {
                        HStack {
                            Text("General".changeLocale(lang: .lang))
                                .foregroundStyle(.white.opacity(0.47))
                            Spacer()
                        }
                        .padding(.bottom, 10)
                        
                        Toggle(isOn: $isNotification) {
                            Text("Notification".changeLocale(lang: .lang))
                                .foregroundStyle(.white)
                        }
                        .tint(colors.saleBG)
                        .frame(height: 53)
                        .padding(.horizontal, 17)
                        .background(colors.circleBG)
                        .cornerRadius(17)
                        
                        HStack {
                            Text("Language".changeLocale(lang: .lang))
                            Text(
                                .lang == "de" ? "GE" :
                                    .lang == "en" ? "ENG" :
                                    .lang == "ru" ? "RU":
                                    .lang == "fr" ? "FR":
                                    .lang == "it" ? "IT":
                                    .lang == "fi" ? "FI":
                                    .lang == "es" ? "ES":
                                    .lang == "pt-PT" ? "PT"
                                : "???"
                            )
                            .foregroundStyle(colors.accentColor)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.custom("Kolobov Lineyka", size: 15))
                                .frame(width: 30, height: 30)
                                .background(colors.checkmarkCircleBG)
                                .cornerRadius(100)
                                .rotationEffect(Angle(degrees: isLanguage ? 90: 0))
                        }
                        .foregroundStyle(.white)
                        .frame(height: 53)
                        .padding(.horizontal, 17)
                        .background(colors.circleBG)
                        .cornerRadius(17)
                        .onTapGesture {
                            impact.impactOccurred()
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isLanguage.toggle()
                            }
                        }
                        
                        HStack {
                            Text("Rate Us".changeLocale(lang: .lang))
                            Spacer()
                        }
                        .foregroundStyle(.white)
                        .frame(height: 53)
                        .padding(.horizontal, 17)
                        .background(colors.circleBG)
                        .cornerRadius(17)
                        .padding(.bottom, 28)
                        .onTapGesture {
                            impact.impactOccurred()
                            if let url = URL(string: "https://apps.apple.com/app/idYOUR_APP_ID") {
                                UIApplication.shared.open(url)
                            }
                        }
                        
                        HStack {
                            Text("Rest".changeLocale(lang: .lang))
                                .foregroundStyle(.white.opacity(0.47))
                            Spacer()
                        }
                        
                        HStack {
                            Text("Privacy Policy".changeLocale(lang: .lang))
                            Spacer()
                        }
                        .foregroundStyle(.white)
                        .frame(height: 53)
                        .padding(.horizontal, 17)
                        .background(colors.circleBG)
                        .cornerRadius(17)
                        .onTapGesture {
                            impact.impactOccurred()
                            if let url = URL(string: "") {
                                UIApplication.shared.open(url)
                            }
                        }
                        
                        HStack {
                            Text("Terms of Use".changeLocale(lang: .lang))
                            Spacer()
                        }
                        .foregroundStyle(.white)
                        .frame(height: 53)
                        .padding(.horizontal, 17)
                        .background(colors.circleBG)
                        .cornerRadius(17)
                        .onTapGesture {
                            impact.impactOccurred()
                            if let url = URL(string: "3") {
                                UIApplication.shared.open(url)
                            }
                        }
                        
                        HStack {
                            Text("Share App".changeLocale(lang: .lang))
                            Spacer()
                        }
                        .foregroundStyle(.white)
                        .frame(height: 53)
                        .padding(.horizontal, 17)
                        .background(colors.circleBG)
                        .cornerRadius(17)
                        .onTapGesture {
                            impact.impactOccurred()
                            shareApp()
                        }
                        
                    }
                    .font(.custom("Kolobov Lineyka", size: 17.19))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.horizontal, 17)
            
            if isLanguage {
                Rectangle()
                    .foregroundStyle(.black.opacity(0.65))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea(.all)
                    .onTapGesture {
                        isLanguage = false
                        selectedLanguage = .lang
                    }
                languageList()
            }
        }
        .onAppear {
            selectedLanguage = .lang
        }
        .frame(maxWidth: screen.width, maxHeight: screen.height)

    }
}

extension Settings {
    func requestReview() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
    
    func languageList() -> some View {
        ScrollView{
            VStack(spacing: 27){
                Text("Choose Language".changeLocale(lang: .lang))
                    .font(.custom("Kolobov Lineyka", size: 16))
                
                ForEach(languagesArray, id: \.self) { item in
                    HStack{
                        Text(
                            item == "de" ? "German".changeLocale(lang: .lang) :
                                item == "en" ? "English".changeLocale(lang: .lang) :
                                item == "ru" ? "Russian".changeLocale(lang: .lang):
                                item == "fr" ? "French".changeLocale(lang: .lang):
                                item == "it" ? "Italian".changeLocale(lang: .lang):
                                item == "fi" ? "Finnish".changeLocale(lang: .lang):
                                item == "es" ? "Spanish".changeLocale(lang: .lang):
                                item == "pt-PT" ? "Portuguese".changeLocale(lang: .lang)
                            : "???"
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Spacer()
                        Image(systemName: item == selectedLanguage ? "checkmark.circle.fill" : "circle.fill")
                            .font(.system(size: 28.82))
                            .foregroundStyle( item != selectedLanguage ?
                                              colors.circleBG :
                                                Color.white,
                                              colors.saleBG
                            )
                    }
                    .background(colors.mainBGColor)
                    .clipShape(Rectangle())
                    .padding(.horizontal, 18.26)
                    .onTapGesture {
                        impact.impactOccurred()
                        withAnimation(.easeInOut(duration: 0.2)){
                            if item != selectedLanguage {
                                selectedLanguage = item
                                print(selectedLanguage)
                            }
                        }
                    }
                }
                
                HStack(spacing: 11.11) {
                    Button {
                        impact.impactOccurred()
                        isLanguage = false
                        selectedLanguage = .lang
                    } label: {
                        Text("Cancel".changeLocale(lang: .lang))
                            .foregroundStyle(colors.cancelFG)
                            .frame(height: 50.63)
                            .frame(maxWidth: .infinity)
                            .background(colors.cancelBG)
                            .cornerRadius(100)
                    }
                    
                    Button {
                        impact.impactOccurred()
                        isLanguage = false
                        UserDefaults.standard.set([selectedLanguage], forKey: "AppleLanguages")
                        String.lang = selectedLanguage
                    } label: {
                        Text("Continue".changeLocale(lang: .lang))
                            .foregroundStyle(.white)
                            .frame(height: 50.63)
                            .frame(maxWidth: .infinity)
                            .background(colors.saleBG)
                            .cornerRadius(100)
                    }
                    
                }
                .font(.custom("Kolobov Lineyka", size: 16))
                .padding(.horizontal, 16.24)
                
            }
            .padding(.top, 24)
            .padding(.bottom, 14.98)
        }
        .font(.custom("Kolobov Lineyka", size: 17))
        .foregroundStyle(.white)
        .frame(height: 500)
        .background(colors.mainBGColor)
        .cornerRadius(25)
        .padding(.horizontal, 26)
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

#Preview {
    Settings()
}
