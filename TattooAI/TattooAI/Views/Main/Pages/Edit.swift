






import SwiftUI

struct Edit: View {
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        VStack(spacing: 0) {
            VStack {
                Text("You can change your tattoo\n- add or remove elements")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.bottom, 28)
                
                Text("Select photo")
                    .font(.system(size: 18, weight: .medium))
                    .padding(.vertical, 14)
                    .padding(.horizontal, 64)
                    .background(Color.white)
                    .cornerRadius(31)
            }
            .position(x: screen.midX, y: screen.midY*1.33)
            
        }
        .frame(width: screen.width, height: screen.height)
        .background(
            Image("EditBG")
                .resizable()
        )
    }
}

#Preview {
    Edit()
}
