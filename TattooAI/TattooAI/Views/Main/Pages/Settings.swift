






import SwiftUI

struct Settings: View {
    
    private let screen = UIScreen.main.bounds
    private let buttons = ["Subscription", "Restore purchases", "History", "Privacy Policy", "Terms of Use"]
    
    @Binding var isPaywall: Bool
    @Binding var isSettingsShow: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(spacing: 0) {
                Image("settings")
                    .padding(.trailing, 8)
                Text("Settings")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white)
                
                Spacer()
                
                Image("xmark-purple")
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isSettingsShow = false
                        }
                    }
            }
            .frame(width: screen.width/1.4)
            .padding(.bottom, 32)
            
            ForEach(buttons, id: \.self) { item in
                HStack(spacing: 8) {
                    Image(item)
                    Text(item)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.white)
                }
                .frame(width: screen.width/1.9, alignment: .leading)
                .padding(.vertical, 12)
                .padding(.horizontal, 14)
                .background(Color(red: 0.16, green: 0.16, blue: 0.17))
                .cornerRadius(50)
                .onTapGesture {
                    switch item {
                    case "Subscription":
                        isPaywall = true
                        isSettingsShow = false
                        
                    default: break
                    }
                }
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(.leading, 30)
        .padding(.top, 70)
        .background(Color(red: 0.09, green: 0.09, blue: 0.1))
    }
}

#Preview {
    ContentView()
}
