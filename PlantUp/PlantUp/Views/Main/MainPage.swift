






import SwiftUI

struct MainPage: View {
    
    @AppStorage("showBottomBar") private var showBar = true
    @AppStorage("isFirstAppear") private var isFirstAppear = true
    @AppStorage("language") private var language = "en"
    @State private var page: Page = .home
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        NavigationView {
            ZStack {
                
                switch page {
                case .home:
                    Home()
                    
                case .diagnose:
                    Diagnose()
                }
                
                switch showBar {
                case true:
                    Image("MainPageBottomBar")
                        .overlay(alignment: .center) {
                            HStack {
                                Image(page == .home ? "HomeActive": "HomeInactive")
                                    .frame(width: .infinity, height: .infinity)
                                    .onTapGesture {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            page = .home
                                        }
                                    }
                                Spacer()
                                Image(page == .diagnose ? "DiagnoseActive": "DiagnoseInactive")
                                    .frame(width: .infinity, height: .infinity)
                                    .onTapGesture {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            page = .diagnose
                                        }
                                    }
                            }
                            .padding(.horizontal, 40)
                        }
                        .overlay(alignment: .bottom) {
                            NavigationLink {
                                CameraView()
                            } label: {
                                Image("ScanCircle")
                                    .padding(.bottom, 37)
                            }
                            
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, 2)
                case false:
                    Text("")
                }
                
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.2)) {
                showBar = true
            }
        }
    }
}

extension MainPage {
    
    enum Page {
        case home
        case diagnose
    }
    
}

#Preview {
    MainPage()
}
