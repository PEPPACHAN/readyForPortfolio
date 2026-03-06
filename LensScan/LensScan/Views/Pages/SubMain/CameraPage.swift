






import SwiftUI
import AVFoundation

struct CameraPage: View {
    @Environment(\.presentationMode) private var presentationMode
    @EnvironmentObject private var tabs: TabSettings
    @AppStorage("scanAmount") private var scanAmount = 2
    @StateObject private var camera = CameraModel()
    @StateObject private var purchaseManager = PurchaseManager.shared
    @State private var isUI = true
    @State private var isScan = false
    @State private var isHistory = false
    @State private var isImagePicker = false
    @Binding var selectedImage: UIImage?
    @State private var localImage: UIImage?
    @State private var progress = 0.0
    @State private var timer: Timer?
    var page: Page = .camera
    
    var body: some View {
        ZStack {
            if localImage == nil {
                CameraPreview(session: camera.session)
                    .ignoresSafeArea()

            } else {
                if let img = localImage {
                    Image(uiImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: .screen.width, height: .screen.height)
                        .ignoresSafeArea()
                }
            }
            

            if isUI {
                Image("scan-frame")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: .screen.width-90)
                    .overlay(alignment: .bottom) {
                        if isScan {
                            Image("scan-line")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: .screen.width-90)
                                .frame(height: (.screen.width/1.29)*progress, alignment: .top)
                            Rectangle()
                                .foregroundStyle(
                                    LinearGradient(
                                        stops: [
                                            Gradient.Stop(color: Color(red: 0.72, green: 0.79, blue: 1).opacity(0.7), location: 0.00),
                                            Gradient.Stop(color: Color(red: 0.64, green: 0.74, blue: 1).opacity(0), location: 1.00),
                                        ],
                                        startPoint: UnitPoint(x: 0.45, y: 0),
                                        endPoint: UnitPoint(x: 0.46, y: 1)
                                    )
                                )
                                .frame(width: .screen.width-90)
                                .frame(height: (.screen.width/1.29)*progress, alignment: .top)

                        }
                    }
                    .offset(y: -50)
                
                VStack {
                    Spacer()
                    

                    HStack {
                        Button {
                            if !isScan {
                                isImagePicker = true
                            }
                        } label: {
                            Image("openGalery")
                                .frame(width: 60, height: 60)
                                .background(Color.black.opacity(0.32))
                                .clipShape(Circle())
                        }
                        
                        Spacer()
                        
                        Button {
                            if !isScan {
                                camera.takePhoto()
                            }
                        } label: {
                            Image("Camera button")
                        }
                        
                        Spacer()
                        
                        Button {
                            if !isScan {
                                isHistory.toggle()
                            }
                        } label: {
                            Image("History")
                                .frame(width: 60, height: 60)
                                .background(Color.black.opacity(0.32))
                                .clipShape(Circle())
                        }
                        
                        
                    }
                    .frame(width: .screen.width/1.3)
                    .padding(.bottom, 41)
                }
            }
        }
        .onChange(of: camera.photo) { _ in
            if scanAmount > 0 || purchaseManager.hasPremium {
                localImage = camera.photo
                isScan = true
                scanAmount -= 1
            } else {
                tabs.state = .paywall
            }
        }
        .onChange(of: localImage) { _ in
            if scanAmount > 0 || purchaseManager.hasPremium {
                isScan = true
                scanAmount -= 1
            } else {
                tabs.state = .paywall
            }
        }
        .onChange(of: isScan, perform: { newValue in
            if newValue {
                startTimer()
            }
        })
        .sheet(isPresented: $isImagePicker) {
            ImagePicker(selectedImage: $localImage)
        }
        .sheet(isPresented: $isHistory, content: {
            History(isCamera: true)
        })
        .onAppear {
            camera.startSession()
        }
        .onDisappear {
            camera.closeCamera()
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 45, height: 45)
                    .background(Color.black.opacity(0.32))
                    .clipShape(Circle())
                    .onTapGesture {
                        presentationMode.wrappedValue.dismiss()
                    }
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Image(camera.isFlashOn ? "flashOn": "flash")
                    .frame(width: 45, height: 45)
                    .background(Color.black.opacity(0.32))
                    .clipShape(Circle())
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            camera.isFlashOn.toggle()
                        }
                    }
            }
        }
    }
}

#Preview {
    MainPage()
}

extension CameraPage {
    enum Page {
        case camera
        case chat
    }
    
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
    
    func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true, block: { _ in
            if progress < 1 {
                progress += 0.01
            } else {
                progress = 0.0
                isScan = false
                switch page {
                case .camera:
                    selectedImage = localImage
                case .chat:
                    selectedImage = localImage
                    presentationMode.wrappedValue.dismiss()
                }
                timer?.invalidate()
                timer = nil
            }
        })
    }
    
}
