






import SwiftUI

struct FirstPage: View {
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        VStack(spacing: 0) {
            Image("Onboard2")
                .resizable()
                .frame(width: screen.width, height: .infinity)
                .aspectRatio(contentMode: .fill)
                .padding(.bottom, Int(screen.width) != 375 ? screen.width/13.4: 0)
            
            Text("Identify Plants")
                .font(.custom("Geologica", size: hasRoundedCorners() ? 32: 28))
                .padding(.bottom, Int(screen.width) != 375 ? screen.width/14.35: 5)
                .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
            
            Text("Take photos of plants and we will\nhelp you learn more about them")
                .font(.custom("Geologica", size: hasRoundedCorners() ? 18: 16))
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
    FirstPage()
}
