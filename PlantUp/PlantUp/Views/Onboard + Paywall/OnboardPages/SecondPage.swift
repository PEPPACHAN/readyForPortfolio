






import SwiftUI

struct SecondPage: View {
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        VStack(spacing: 0) {
            Image("Onboard3")
                .resizable()
                .frame(width: screen.width, height: .infinity)
                .aspectRatio(contentMode: .fill)
                .padding(.bottom, Int(screen.width) != 375 ? screen.width/13.4: 0)
                .padding(.horizontal, 25)
            
            Text("Diagnose your plants")
                .font(.custom("Geologica", size: 32))
                .padding(.bottom, Int(screen.width) != 375 ? screen.width/14.35: 5)
                .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
            
            Text("Point your camera at damaged\nleaves to find out what the plant\nis sick with and how to cure it")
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
    SecondPage()
}
