






import SwiftUI

struct ThirdPage: View {
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        VStack(spacing: 0) {
            Image("Onboard4")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: screen.width-36)
                .aspectRatio(contentMode: .fill)
                .padding(.bottom, Int(screen.width) != 375 ? screen.width/13.4: 0)
            
            Text("Save favorite")
                .font(.custom("Geologica", size: 32))
                .padding(.bottom, Int(screen.width) != 375 ? screen.width/14.35: 5)
                .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
            
            Text("Save interesting and favorite\nflowers to find them quickly")
                .font(.custom("Geologica", size: 18))
                .fontWeight(.medium)
                .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                .lineLimit(3)
                .padding(.bottom, 50)
                .aspectRatio(contentMode: .fill)
                .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    ThirdPage()
}
