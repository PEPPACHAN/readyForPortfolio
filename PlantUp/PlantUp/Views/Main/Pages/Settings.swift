






import SwiftUI

struct Settings: View {
    
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("showBottomBar") private var showBar = true
    @AppStorage("language") private var language = "en"
    private let languagesArr = ["en", "fr", "es", "de", "ru", "it"]
    @State private var isLanguage = false
    
    var body: some View {
        NavigationView {
            
            VStack(spacing: 0) {
                HStack {
                    Text("Settings".changeLocale(lang: language))
                        .font(.custom("Geologica", size: 18))
                        .fontWeight(.bold)
                        .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                        .frame(maxWidth: .infinity)
                        .overlay(alignment: .leading) {
                            HStack {
                                Image("BackArrow")
                                Text("Back")
                                    .font(.custom("Geologica", size: 18))
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color(red: 234/255, green: 247/255, blue: 234/255))
                            }
                            .padding(4)
                            .padding(.trailing, 6)
                            .background {
                                Color(red: 56/255, green: 147/255, blue: 83/255)
                            }
                            .cornerRadius(42)
                            .onTapGesture {
                                presentationMode.wrappedValue.dismiss()
                            }
                            
                        }
                }
                .padding(.bottom, 24)
                .padding(.horizontal, 17)
                
                NavigationLink {
                    Paywall()
                        .offset(y: 33)
                } label: {
                    Image("PaywallPlate")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity)
                        .overlay(alignment: .topTrailing) {
                            VStack(alignment: .leading, spacing: 0) {
                                Text("Unlimited Access".changeLocale(lang: language))
                                    .font(.custom("Geologica", size: 18))
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                                    .padding(.top, 18)
                                    .padding(.trailing, 12)
                                    .padding(.bottom, 6)
                                
                                HStack(spacing: 7) {
                                    Image("scan")
                                    Text("Any identify")
                                        .font(.custom("Geologica", size: 12))
                                        .foregroundStyle(
                                            Color(red: 234/255, green: 247/255, blue: 234/255)
                                        )
                                }
                                .padding(.bottom, 4)
                                .padding(.leading, 9)
                                
                                HStack(spacing: 7) {
                                    Image("grow")
                                    Text("Care about your plants")
                                        .font(.custom("Geologica", size: 12))
                                        .foregroundStyle(
                                            Color(red: 234/255, green: 247/255, blue: 234/255)
                                        )
                                        .multilineTextAlignment(.leading)
                                }
                                .padding(.leading, 17)
                                
                            }
                        }
                        .padding(.horizontal)

                }
                
                ScrollView {
                    VStack (spacing: 12) {
                        HStack {
                            Text("Languages")
                                .font(.custom("Geologica", size: 14))
                                .fontWeight(.medium)
                            
                            Spacer()
                            Image("chevronRight")
                                .rotationEffect(.degrees(isLanguage ? 90: 0))
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .foregroundStyle(.black)
                        .background(Color(red: 247/255, green: 245/255, blue: 244/255))
                        .cornerRadius(37)
                        .onTapGesture {
                            withAnimation(.spring(duration: 0.2)) {
                                isLanguage.toggle()
                            }
                        }
                        
                        if isLanguage {
                            ForEach(languagesArr, id: \.self) { item in
                                languagesList(lang: item)
                            }
                        }
                        
                        HStack {
                            Text("Terms of Use")
                                .font(.custom("Geologica", size: 14))
                                .fontWeight(.medium)
                            
                            Spacer()
                            Image("chevronRight")
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .foregroundStyle(.black)
                        .background(Color(red: 247/255, green: 245/255, blue: 244/255))
                        .cornerRadius(37)
                        
                        HStack {
                            Text("Privacy Policy")
                                .font(.custom("Geologica", size: 14))
                                .fontWeight(.medium)
                            
                            Spacer()
                            Image("chevronRight")
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .foregroundStyle(.black)
                        .background(Color(red: 247/255, green: 245/255, blue: 244/255))
                        .cornerRadius(37)
                        
                    }
                    .padding(.horizontal)
                    
                }
                .padding(.top, 12)
                
            }
        }
        .onAppear {
            withAnimation(.spring(duration: 0.2)) {
                showBar = false
            }
        }
        .onDisappear {
            withAnimation(.spring(duration: 0.2)) {
                showBar = true
            }
        }
        .navigationBarBackButtonHidden()
    }
}

extension Settings {
    func languagesList(lang: String) -> some View {
        ScrollView {
            Rectangle()
                .frame(maxWidth: .infinity)
                .frame(height: 20)
                .foregroundStyle(Color.white)
                .overlay {
                    HStack {
                        switch lang {
                        case "en":
                            Text("English")
                                .font(.custom("Geologica", size: 14))
                            Spacer()
                            Image("chevronRight")
                            
                        case "fr":
                            Text("French")
                                .font(.custom("Geologica", size: 14))
                            Spacer()
                            Image("chevronRight")
                            
                        case "es":
                            Text("Spanish")
                                .font(.custom("Geologica", size: 14))
                            Spacer()
                            Image("chevronRight")
                            
                        case "de":
                            Text("Deutsch")
                                .font(.custom("Geologica", size: 14))
                            Spacer()
                            Image("chevronRight")
                            
                        case "ru":
                            Text("German")
                                .font(.custom("Geologica", size: 14))
                            Spacer()
                            Image("chevronRight")
                            
                        case "it":
                            Text("Italian")
                                .font(.custom("Geologica", size: 14))
                            Spacer()
                            Image("chevronRight")
                            
                        default:
                            Text("Unknown")
                                .font(.custom("Geologica", size: 14))
                        }
                    }
            }
            .padding(.horizontal)
            .onTapGesture {
                withAnimation(.spring(duration: 0.2)) {
                    language = lang
                    isLanguage = false
                }
            }
        }
    }
}


#Preview {
    Settings()
}
