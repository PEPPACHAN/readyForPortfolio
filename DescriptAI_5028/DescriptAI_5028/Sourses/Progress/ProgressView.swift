






import SwiftUI

struct TranscriptionProgressView: View {
    @EnvironmentObject private var pageManager: PageManager
    @Binding var progress: Double
    let fileName: String
    
    var body: some View {
        VStack(spacing: 0) {

            Text("Progress")
                .frame(maxWidth: .infinity)
                .overlay(alignment: .leading) {
                    Button {
                        pageManager.selectedPage = .main
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(width: 44, height: 52)
                            .background(Color.gray.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                            .padding()
                    }
                    
                }
                .padding(.bottom, 30)
                .padding(.top)
                .background(
                    Color.white
                        .clipShape(.rect(cornerRadii: RectangleCornerRadii(bottomLeading: 40, bottomTrailing: 40)))
                        .ignoresSafeArea()
                )
                .padding(.bottom, 4)
            
            
            VStack(spacing: 0) {
                Spacer()
                

                VStack(spacing: 24) {

                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundColor(.accentColor)
                    
                    VStack {

                        Text("Processing your video...")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(.black)
                        
                        Text("This won't take long.")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    
                }
                
                Spacer()
                

                Text(fileName)
                    .font(.system(size: 15))
                    .foregroundColor(.black)
                    .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                Color.white
                    .clipShape(.rect(cornerRadii: RectangleCornerRadii(topLeading: 40, topTrailing: 40)))
                    .ignoresSafeArea()
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.circleBG)
    }
}

