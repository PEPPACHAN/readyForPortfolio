






import SwiftUI
import SwiftUIIntrospect

struct Camera: View {
    @Environment(\.presentationMode) private var pres
    @State private var picker = false
    @State private var searched = false
    @State private var searchView = false
    var isGal: Bool
    @State private var history: HistoryDB?
    @StateObject private var cam: CameraModel = .shared
    @State private var img: UIImage?
    @State private var result: ScanResult?
    @State private var isLike = false
    var isHistory: Bool
    
    init(isGal: Bool, result: ScanResult?, history: HistoryDB?) {
        self.isGal = isGal
        self.result = result
        self.history = history
        self.isHistory = history != nil
    }
    
    var body: some View {
        ZStack {
            VStack {
                if isHistory || cam.image != nil {
                    Headers(
                        pres: pres,
                        result: $result,
                        searched: $searched,
                        searchView: $searchView,
                        isHistory: isHistory
                    )
                }
                
                Page(
                    picker: $picker,
                    searchView: $searchView,
                    searched: $searched,
                    isLike: $isLike,
                    result: $result,
                    isGal: isGal,
                    isHistory: isHistory
                )
                
            }
            .frame(maxWidth: .size.width, maxHeight: .size.height)
            .background(Color.black)
            .sheet(isPresented: $picker) {
                ImgPicker(selectedImage: $img)
            }
            .onChange(of: img) { _ in
                cam.image = img
            }
            
            if searchView {
                SearchSheet(
                    searched: $searched,
                    searchView: $searchView,
                    result: $result,
                    history: $history
                )
            }
        }
        .navigationBarBackButtonHidden()
    }
    
}




