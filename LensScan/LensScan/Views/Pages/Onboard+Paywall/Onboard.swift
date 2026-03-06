






import SwiftUI

struct Onboard: View {
    
    @State private var currentPage = 0
    private let titleColors: [Color] = [.accent, .acGreen, .acYellow, .acRed]
    private let title = ["Scan and explore", "Get to know", "Monitor", "Find"]
    private let titleDisc = ["the world around you", "your pet again", "the healthiness of your meals", "coins and find out their origin and denomination"]
    
    var body: some View {
            
            ZStack {
                VStack(spacing: 0) {
                if currentPage < 4 {
                    VStack(spacing: 0) {
                        Text("Skip".changeLocale())
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.white.opacity(0.51))
                            .frame(width: .screen.width-21, alignment: .trailing)
                            .onTapGesture {
                                currentPage = 4
                            }
                        
                        Text(title[currentPage].changeLocale())
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 20)
                            .background(titleColors[currentPage].animation(.easeInOut, value: currentPage))
                            .cornerRadius(36)
                            .padding(.top, 12)
                        
                        Text(titleDisc[currentPage].changeLocale())
                            .font(.system(size: 26, weight: .medium))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                            .frame(width: .screen.width-70)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 60)
                    
                    Spacer()
                    Button {
                        if currentPage < 5 {
                            currentPage += 1
                        }
                    } label: {
                        Text("Continue".changeLocale())
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.black)
                            .frame(width: .screen.width-70, height: 65)
                            .background(Color.white)
                            .cornerRadius(94)
                    }
                    .padding(.bottom, 24)
                } else {
                    Paywall()
                        .padding(.top, 90)
                }
                

                HStack {

                    ForEach(0..<5) { index in
                        Rectangle()
                            .foregroundStyle(index == currentPage ? .white : .white.opacity(0.35))
                            .frame(width: 60, height: 4)
                            .clipShape(.capsule)
                            .animation(.easeInOut, value: currentPage)
                    }
                }
                .frame(maxWidth: .screen.width)
                .padding(.bottom, 70)
            }
            
        }
        .frame(width: .screen.width, height: .screen.height)
        .background(
            Image("onboard\(currentPage+1)")
                .resizable()
                .ignoresSafeArea()
                .animation(.easeInOut, value: currentPage)
        )
        .background(Color.black)
    }
}

#Preview {
    Onboard()
}
