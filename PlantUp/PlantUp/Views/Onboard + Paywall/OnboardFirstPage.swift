






import SwiftUI

struct OnboardFirstPage: View {
    @AppStorage("language") private var language = "en"
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        NavigationView {
            VStack {
                Spacer()
                
                Image("Onboard1")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: screen.width-84)
                    .padding(.bottom, hasRoundedCorners() ? 25.33: 0)
                
                Spacer()
                
                Text("Plant Up".changeLocale(lang: language))
                    .font(.custom("Geologica", size: hasRoundedCorners() ? 54: 34))
                    .fontWeight(.bold)
                    .foregroundStyle(Color(red: 65/255, green: 162/255, blue: 94/255))
                Text("Let's take care of your plants\ntogether".changeLocale(lang: language))
                    .font(.custom("Geologica", size: hasRoundedCorners() ? 28: 25))
                    .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 18)
                    .padding(.bottom)
                    .overlay(alignment: .bottomTrailing) {
                        NavigationLink {
                            Onboard()
                        } label: {
                            Text("Get Started".changeLocale(lang: language))
                                .font(.custom("Geologica", size: 18))
                                .foregroundStyle(Color(red: 234/255, green: 247/255, blue: 234/255))
                                .padding(.vertical, 15)
                                .padding(.horizontal, 16)
                                .background(Color(red: 56/255, green: 147/255, blue: 83/255))
                                .cornerRadius(27)
                                .padding(.trailing, 17)
                                .offset(y: Int(screen.height) != 667 ? 20: 0)
                        }

                    }
                
                Spacer()
            }
        }
    }
}

#Preview {
    OnboardFirstPage()
}
