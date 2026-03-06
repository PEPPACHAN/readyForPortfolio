import SwiftUI

struct Headers: View {
    @StateObject private var cam: CameraModel = .shared
    @Binding var pres: PresentationMode
    @Binding var result: ScanResult?
    @Binding var searched: Bool
    @Binding var searchView: Bool
    var isHistory: Bool
    var body: some View {

























        Text("Crop your photo".translate())
            .font(.geologica(size: 14.33227))
            .foregroundStyle(.white)
            .padding(.vertical, 11)
            .padding(.horizontal, 23)
            .background(Color(red: 0.09, green: 0.09, blue: 0.09))
            .clipShape(Capsule())
            .frame(maxWidth: .infinity)
            .overlay(alignment: .leading) {
                Button {
                    cam.image = nil
                    searched = false
                    searchView = false
                    if let _ = result {
                        $pres.wrappedValue.dismiss()
                    }
                } label: {
                    Image("back button cam")
                }
            }
            .padding(.horizontal, 16)
        
    }
}

