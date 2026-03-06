






import SwiftUI

struct SettingsPageView: View {
    
    @Environment(\.presentationMode) private var presentationMode
    @State private var appColorAccent = LinearGradient(
        stops: [
            Gradient.Stop(color: Color(red: 0.53, green: 0.53, blue: 1), location: 0.00),
            Gradient.Stop(color: Color(red: 0.44, green: 0.44, blue: 0.96), location: 0.25),
            Gradient.Stop(color: Color(red: 0.35, green: 0.35, blue: 0.92), location: 0.50),
            Gradient.Stop(color: Color(red: 0.26, green: 0.26, blue: 0.88), location: 0.75),
            Gradient.Stop(color: Color(red: 0.17, green: 0.17, blue: 0.85), location: 1.00),
        ],
        startPoint: UnitPoint(x: 0, y: 0.5),
        endPoint: UnitPoint(x: 1, y: 0.5)
    )
    @StateObject private var purchaseManager = PurchaseManager.shared
    @AppStorage("language") private var language = ""
    
    var body: some View {
        ZStack {
            VStack(spacing: 5) {
                Text("Settings".changeLocale(lang: language))
                    .font(.system(size: 24, weight: .semibold))
                    .padding(.bottom, 25)
                    .padding(.top, 30)

                Button {
                    withAnimation(.easeInOut(duration: 0.3)){
                        purchaseManager.isPurchasedShow = true
                    }
                } label: {
                    HStack{
                        Image("crown")
                        Text("GetPremium".changeLocale(lang: language))
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(appColorAccent)
                    .cornerRadius(10)
                    .padding(.bottom, 20)
                }
                

                Button {

                } label: {
                    RoundedRectangle(cornerRadius: 10)
                        .foregroundStyle(.white)
                        .frame(height: 50)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .shadow(color: Color.init(red: 233/255, green: 239/255, blue: 245/255), radius: 12, y: 2)
                        .overlay {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(
                                        Color.white,
                                        appColorAccent
                                    )
                                    .font(.system(size: 22))
                                Text("InviteAfriend".changeLocale(lang: language))
                                Spacer()
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .padding(.horizontal, 15)
                            
                        }
                }
                
                Button {

                } label: {
                    RoundedRectangle(cornerRadius: 10)
                        .foregroundStyle(.white)
                        .frame(height: 50)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .shadow(color: Color.init(red: 233/255, green: 239/255, blue: 245/255), radius: 12, y: 2)
                        .overlay {
                            HStack {
                                Image("music-square-remove")
                                    .foregroundStyle(
                                        Color.white,
                                        Color(red: 0.93, green: 0.93, blue: 0.94)
                                    )
                                Text("FailedAudio".changeLocale(lang: language))
                                Spacer()
                            }
                            .padding(.horizontal, 15)
                            .font(.system(size: 16, weight: .semibold))
                        }
                }
                
                Button {

                } label: {
                    RoundedRectangle(cornerRadius: 10)
                        .foregroundStyle(.white)
                        .frame(height: 50)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .shadow(color: Color.init(red: 233/255, green: 239/255, blue: 245/255), radius: 12, y: 2)
                        .overlay {
                            HStack {
                                Image("lock")
                                    .foregroundStyle(
                                        Color.white,
                                        Color(red: 0.93, green: 0.93, blue: 0.94)
                                    )
                                Text("TermsOfUse".changeLocale(lang: language))
                                Spacer()
                            }
                            .padding(.horizontal, 15)
                            .font(.system(size: 16, weight: .semibold))
                        }
                }
                
                Button {

                } label: {
                    RoundedRectangle(cornerRadius: 10)
                        .foregroundStyle(.white)
                        .frame(height: 50)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .shadow(color: Color.init(red: 233/255, green: 239/255, blue: 245/255), radius: 12, y: 2)
                        .overlay {
                            HStack {
                                Image("security-safe")
                                    .foregroundStyle(
                                        Color.white,
                                        Color(red: 0.93, green: 0.93, blue: 0.94)
                                    )
                                Text("PrivacyPolicy".changeLocale(lang: language))
                                Spacer()
                            }
                            .padding(.horizontal, 15)
                            .font(.system(size: 16, weight: .semibold))
                        }
                }
                
                Button {

                } label: {
                    RoundedRectangle(cornerRadius: 10)
                        .foregroundStyle(.white)
                        .frame(height: 50)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .shadow(color: Color.init(red: 233/255, green: 239/255, blue: 245/255), radius: 12, y: 2)
                        .overlay {
                            HStack {
                                Image("security-safe")
                                    .foregroundStyle(
                                        Color.white,
                                        Color(red: 0.93, green: 0.93, blue: 0.94)
                                    )
                                Text("ContactUs".changeLocale(lang: language))
                                Spacer()
                            }
                            .padding(.horizontal, 15)
                            .font(.system(size: 16, weight: .semibold))
                        }
                }
                Spacer()
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 14)
            
            if purchaseManager.isPurchasedShow {
                ProductsPageView()
                    .frame(maxWidth: .infinity)
                    .background(
                        appColorAccent
                    )
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                HStack(spacing: 0) {
                    Image("Back Icon")
                    Text("Back")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundStyle(.black)
                .onTapGesture {
                    presentationMode.wrappedValue.dismiss()
                }
            }
        }
    }
}

#Preview {
    SettingsPageView()
}
