






import SwiftUI

struct GeneratedImage: View {
    private let screen = UIScreen.main.bounds
    @Binding var isImageGenerated: Bool
    @Binding var prompt: String
    @Binding var isLoading: Bool
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Generation")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .overlay(alignment: .leading) {
                        Image("xmark-purple")
                            .onTapGesture {
                                prompt = ""
                                
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    isImageGenerated = false
                                }
                            }
                    }
                    .padding(.horizontal, 25)
                    .position(x: screen.midX, y: Int(screen.height) != 667 ? 70: 30)
                
                VStack(spacing: 0) {
                    HStack(spacing:12) {
                        NavigationLink {
                            PhotoEditing(page: .generated, image: "tattoo1")
                        } label: {
                            Image("tattoo1")
                                .resizable()
                                .frame(width: screen.width/2.48, height: screen.height/4.63)
                                .aspectRatio(contentMode: .fit)
                                .overlay(alignment: .bottomTrailing) {
                                    Image("arrow-right")
                                        .padding(8)
                                }
                        }
                        
                        NavigationLink {
                            PhotoEditing(page: .generated, image: "tattoo2")
                        } label: {
                            Image("tattoo2")
                                .resizable()
                                .frame(width: screen.width/2.48, height: screen.height/4.63)
                                .aspectRatio(contentMode: .fit)
                                .overlay(alignment: .bottomTrailing) {
                                    Image("arrow-right")
                                        .padding(8)
                                }
                        }
                        
                    }
                    .padding(.bottom)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Prompt")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                        
                        Text(prompt)
                            .font(.system(size: 14))
                            .foregroundStyle(Color(red: 0.88, green: 0.88, blue: 0.88))
                    }
                    .frame(width: screen.width-80, alignment: .leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.25, green: 0.02, blue: 0.68))
                    .cornerRadius(15)
                    
                }
                .position(x: screen.midX, y: -screen.minY)
                
                Text("New Generation")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.black)
                    .frame(width: screen.width-136)
                    .padding(.vertical, 14)
                    .background(Color.white)
                    .cornerRadius(31)
                    .position(x: screen.midX, y: screen.midY/2.1)
                    .onTapGesture {
                        isImageGenerated = false
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
                            isLoading = true
                        }
                    }
                
            }
            .frame(width: screen.width, height: screen.height)
            .background(Color(red: 0.09, green: 0.09, blue: 0.1))
            
        }
        .frame(width: screen.width, height: screen.height)
        
    }
}

#Preview {
    ContentView()
}
