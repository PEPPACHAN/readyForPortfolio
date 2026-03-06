






import SwiftUI

struct Girls: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var purchaseManager = PurchaseManager()
    @AppStorage("paywall") private var isPaywall = false
    
    private let colors = AppColors()
    private let screen = UIScreen.main.bounds
    private let models = ["model1", "model2", "model3"]
    private let modelsName = ["Jane Cooper", "Liya Reltey", "Dianne Russell"]
    private let modelsAge = ["21 years old", "24 years old", "23 years old"]
    private let modelsDescription = [
        "A beautiful girl with curvy worms is already waiting for you",
        "A young and hot girl who craves gentle touches",
        "Burning nymphomaniac wants your touch, do it"
    ]
    private let modelsEmoji = ["🔥", "😍", "😘"]
    
    @State private var isInfo = false
    
    var body: some View {





        ScrollView {
            ForEach(0..<models.count, id: \.self) { index in
                    NavigationLink {
                        GirlsDetail(
                            modelName: modelsName[index],
                            model: models[index]
                        )
                    } label: {
                        VStack(spacing: 0) {
                            Image(models[index])
                                .frame(width: screen.width-36, height: 358)
                                .offset(y: 60)
                                .aspectRatio(contentMode: .fit)
                                .cornerRadius(31.89)
                                .padding(.bottom, 15.43)
                                .overlay(alignment: .topTrailing) {
                                    Text(modelsEmoji[index])
                                        .padding(11)
                                        .background(Color.black.opacity(0.29))
                                        .background(.ultraThinMaterial)
                                        .clipShape(Circle())
                                        .padding(8.23)
                                    
                                }
                            
                            HStack {
                                Text(modelsName[index].changeLocale(lang: .lang))
                                    .fontWeight(.semibold)
                                Spacer()
                                Text(modelsAge[index].changeLocale(lang: .lang))
                                    .fontWeight(.semibold)
                            }
                            .font(.custom("Inter", size: 16.46))
                            .foregroundStyle(.white)
                            .frame(width: screen.width/1.28)
                            .padding(.bottom, 11.89)
                            
                            Text(modelsDescription[index].changeLocale(lang: .lang))
                                .font(.custom("Inter", size: 13.67))
                                .frame(width: screen.width/1.8, alignment: .leading)
                                .frame(width: screen.width/1.28, alignment: .leading)
                                .foregroundStyle(.white.opacity(0.53))
                                .padding(.bottom, 20.52)
                        }
                        .multilineTextAlignment(.leading)
                        .background(Color.white.opacity(0.06))
                        .cornerRadius(31.89)
                        .padding(.bottom, 16)
                        
                    }
                
            }
        }
        .frame(width: screen.width-36)
        .padding(.top, hasRoundedCorners() ? 0: 16)




        .frame(maxWidth: screen.width, maxHeight: screen.height)


































        }
}

extension Girls {
    func info() -> some View {
        ZStack {
            Color.black.opacity(0.78)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                Text("Touch Girl. Why?".changeLocale(lang: .lang))
                    .font(.custom("ActayWide-bold", size: 23.73))
                    .frame(width: screen.width/1.29, alignment: .leading)
                    .padding(.top, 35)
                
                Text(
                    "We know that it can sometimes be difficult to give up addiction, so we suggest that you do it slowly, for the best effect, and this is why this mode was added  If you want to play, click on the girl's picture, if you want to chat with her, click on the chat button".changeLocale(lang: .lang)
                )
                .font(.custom("Kolobov Lineyka", size: 16.49))
                .frame(width: screen.width/1.29)
                
                Button {
                    isInfo = false
                } label: {
                    Text("Okay, good")
                        .font(.custom("Kolobov Lineyka", size: 16))
                        .frame(width: screen.width/1.55)
                        .padding(.vertical, 17)
                        .background(colors.accentColor)
                        .clipShape(Capsule())
                        .padding(.bottom, 23)
                    
                }
                
            }
            .frame(width: screen.width-32)
            .background(colors.mainBGColor)
            .foregroundStyle(.white)
            .cornerRadius(25)
        }
    }
}

#Preview {
    ContentView()
}
