
import SwiftUI
import AVFoundation

struct Page: View {
    @StateObject private var cam: CameraModel = .shared
    @Binding var picker: Bool
    @Binding var searchView: Bool
    @Binding var searched: Bool
    @Binding var isLike: Bool
    @Binding var result: ScanResult?
    var isGal: Bool
    var isHistory: Bool
    
    var body: some View {
        if isHistory || cam.image != nil {
            VStack {
                Image(uiImage: cam.image ?? result?.scanImage ?? UIImage())
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 26))
                    .frame(maxWidth: .size.width, maxHeight: .infinity, alignment: .top)
                    .padding(.bottom, 36)
                    .onAppear {
                        searchView = true
                    }
            }
        } else {
            AccessCameraView(selectedImage: $cam.image, isGallery: isGal, dismissFunction: {})
                .tint(.black.opacity(0.72))
                .background(.black)
            
            












            
        }
        
    }
}






























































