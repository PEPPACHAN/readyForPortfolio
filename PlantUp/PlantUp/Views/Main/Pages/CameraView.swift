






import SwiftUI
import AVFoundation


struct CameraView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \FlowerInfo.timestamp, ascending: true)],
        animation: .default)
    private var notes: FetchedResults<FlowerInfo>
    
    @Environment(\.presentationMode) private var presentationMode
    @StateObject private var camera = CameraModel()
    @StateObject private var api = APIService()
    @AppStorage("language") private var language = "en"
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var loadingImage: Bool = true
    
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        ZStack {
            CameraPreview(session: camera.session)
                .ignoresSafeArea()
            

            VStack {
                Spacer()
                

                Image("scan frame")
                
                Spacer()
                
                HStack(spacing: 19) {
                    Text("Diagnose")
                        .fontWeight(.semibold)
                        .foregroundColor(camera.mode == .diagnose ? Color(red: 0.92, green: 0.97, blue: 0.92): Color(red: 0.7, green: 0.7, blue: 0.7))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(camera.mode == .diagnose ? Color(red: 0.22, green: 0.58, blue: 0.33): Color.white)
                        .clipShape(Capsule())
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                camera.mode = .diagnose
                            }
                        }
                    
                    Text("Identify")
                        .fontWeight(.semibold)
                        .foregroundColor(camera.mode == .identify ? Color(red: 0.92, green: 0.97, blue: 0.92): Color(red: 0.7, green: 0.7, blue: 0.7))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(camera.mode == .identify ? Color(red: 0.22, green: 0.58, blue: 0.33): Color.white)
                        .clipShape(Capsule())
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                camera.mode = .identify
                            }
                        }
                    
                }
                .font(.custom("Geologica", size: 14))
                .padding(3)
                .background(Color.white)
                .clipShape(Capsule())
                
                

                HStack {
                    Button(action: {
                        showImagePicker = true
                    }) {
                        Image("show media")
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        camera.moc = viewContext
                        camera.takePhoto()
                    }) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 70, height: 70)
                            .padding(10)
                            .background(Color.white.opacity(0.7))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        camera.toggleFlash()
                    }) {
                        Image(camera.isFlashOn ? "flashlight on" : "flashlight off")
                    }
                }
                .padding()
                .padding(.bottom, 40)
            }
            
            if camera.showInfoPopup {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                
                VStack(spacing: 18) {
                    Text("Photo Tips")
                        .font(.custom("Geologica", size: 20))
                        .fontWeight(.medium)
                        .padding(.top, 26)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("1. Place the plant in the center of the frame")
                        Text("2. Try to choose a place with good lighting")
                    }
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 38)
                    
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            camera.showInfoPopup = true
                        }
                    } label: {
                        Text("Ok")
                            .font(.custom("Geologica", size: 18))
                            .fontWeight(.bold)
                            .foregroundStyle(Color(red: 234/255, green: 247/255, blue: 234/255))
                            .frame(width: screen.width/2.58, height: screen.height/17.75)
                            .background(Color(red: 56/255, green: 147/255, blue: 83/255))
                            .cornerRadius(27)
                            .padding(.bottom, 26)
                    }

                    
                }
                .font(.custom("Geologica", size: 16))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(20)
                .padding(.horizontal, 15)
            }
            
            if api.isLoading {
                Color.black.opacity(0.6)
                    .frame(width: screen.width, height: screen.height)
                
                VStack(spacing: 0) {
                    Image(loadingImage ? "grow1": "grow2")
                        .padding(.bottom, 18)
                    Text("Loading...")
                        .font(.custom("Geologica", size: 18))
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.13, green: 0.27, blue: 0.33))
                        .padding(.bottom, 8)
                    Text("Identifying... Please wait a little bit")
                        .font(.custom("Geologica", size: 18))
                        .foregroundStyle(.black)
                    
                }
                .onAppear {
                    loadingImageSwitcher()
                }
                .frame(width: screen.width/1.38)
                .padding(.vertical, 26)
                .padding(.horizontal, 38)
                .background(Color.white)
                .cornerRadius(20)
                
            }
            
            if api.responseError != "" {
                Color.black.opacity(0.6)
                    .frame(width: screen.width, height: screen.height)
                
                VStack(spacing: 0) {
                    Text(api.responseError)
                        .font(.custom("Geologica", size: 16))
                        .foregroundStyle(.black)
                        .padding(.bottom, 18)
                    
                    Button {
                        api.responseError = ""
                    } label: {
                        Text("Ok".changeLocale(lang: language))
                            .font(.custom("Geologica", size: 18))
                            .fontWeight(.bold)
                            .foregroundColor(Color(red: 0.92, green: 0.97, blue: 0.92))
                            .padding(.vertical, 15)
                            .padding(.horizontal, 63)
                            .background(Color(red: 0.22, green: 0.58, blue: 0.33))
                            .clipShape(Capsule())
                        
                    }

                    
                }
                .frame(width: screen.width/1.38)
                .padding(.vertical, 26)
                .padding(.horizontal, 38)
                .background(Color.white)
                .cornerRadius(20)
            }
            
        }
        .frame(width: screen.width, height: screen.height)
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                HStack {
                    Image("BackArrow")
                    Text("Back")
                        .font(.custom("Geologica", size: 18))
                        .fontWeight(.medium)
                        .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                }
                .padding(4)
                .padding(.trailing, 6)
                .background {
                    Color.white
                }
                .cornerRadius(42)
                .onTapGesture {
                    camera.closeCamera()
                    presentationMode.wrappedValue.dismiss()
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text("Plant Up".changeLocale(lang: language))
                    .font(.custom("Geologica", size: 18))
                    .fontWeight(.bold)
                    .foregroundStyle(
                        !camera.showInfoPopup ? Color(red: 32/255, green: 69/255, blue: 83/255):
                            api.responseError != "" ? Color(red: 32/255, green: 69/255, blue: 83/255):
                            Color(red: 234/255, green: 247/255, blue: 234/255)
                    )
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                    Image(systemName: "info.circle")
                        .padding()
                        .foregroundStyle(.white)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                camera.showInfoPopup = true
                            }
                        }
            }
            
        }
        .onAppear {
            camera.api = api
            camera.startSession()
        }
    }
    
}

extension CameraView {
    struct CameraPreview: UIViewRepresentable {
        var session: AVCaptureSession

        func makeUIView(context: Context) -> UIView {
            let view = UIView(frame: .zero)
            let previewLayer = AVCaptureVideoPreviewLayer(session: session)
            previewLayer.videoGravity = .resizeAspectFill
            previewLayer.frame = view.bounds
            view.layer.addSublayer(previewLayer)

            DispatchQueue.main.async {
                previewLayer.frame = view.bounds
            }

            return view
        }

        func updateUIView(_ uiView: UIView, context: Context) {
            if let previewLayer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
                previewLayer.frame = uiView.bounds
            }
        }
    }
    
    func loadingImageSwitcher() {
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true, block: { timer in
            if api.isLoading {
                withAnimation(.easeInOut(duration: 0.5)) {
                    loadingImage.toggle()
                }
            } else {
                timer.invalidate()
            }
        })
    }
}

#Preview {
    ContentView()
}
