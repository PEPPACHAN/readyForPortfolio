







import Foundation
import CoreData
import SwiftUI
import UIKit
import PhotosUI
import StoreKit
import AVFoundation



final class PurchaseManager: ObservableObject {
    static let shared = PurchaseManager()
    
    let productIds = ["com.weeklyaccess", "com.monthlyaccess", "com.yearlyaccess"]
    @AppStorage("paywall") private var isPaywall = false
    
    @Published private(set) var products: [Product] = []
    @Published private(set) var purchasedProductIDs = Set<String>()
    @Published var choice: Product?
    
    private var productsLoaded = false
    private var updates: Task<Void, Never>? = nil
    
    init() {
        Task {
            do {
                try await self.loadProducts()
                await self.updatePurchasedProducts()
            } catch {
                print("no products: \(error.localizedDescription)")
            }
        }
        self.updates = observeTransactionUpdates()
    }
    
    deinit {
        self.updates?.cancel()
    }
    
    var hasUnlockedPro: Bool {
        return !self.purchasedProductIDs.isEmpty
    }
    
    func loadProducts() async throws {
        guard !self.productsLoaded else { return }
        self.products = try await Product.products(for: productIds).sorted(by: { $0.price < $1.price })
        self.choice = self.products.first
        self.productsLoaded = true
    }
    
    func purchase(_ product: Product) async throws {
        let result = try await product.purchase()
        
        switch result {
        case let .success(.verified(transaction)):
            await transaction.finish()
            isPaywall = false
            await self.updatePurchasedProducts()
        case .success(.unverified(_, _)):
            break
        case .pending:
            break
        case .userCancelled:
            break
        @unknown default:
            break
        }
    }
    
    func restore() {
        Task {
            do {
                try await AppStore.sync()
            } catch {
                print(error.localizedDescription)
            }
        }
    }
    
    func updatePurchasedProducts() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else {
                continue
            }
            
            if transaction.revocationDate == nil {
                self.purchasedProductIDs.insert(transaction.productID)
            } else {
                self.purchasedProductIDs.remove(transaction.productID)
            }
        }
    }
    
    private func observeTransactionUpdates() -> Task<Void, Never> {
        Task(priority: .background) {
            for await verificationResult in Transaction.updates {
                do {
                    let transaction = try checkVerified(verificationResult)
                    print("Обновлена транзакция для продукта \(transaction.productID)")
                    
                    await transaction.finish()
                } catch {
                    print("Ошибка верификации транзакции: \(error)")
                }
                await self.updatePurchasedProducts()
            }
        }
    }
    
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let transaction):
            return transaction
        }
    }
}


class CameraModel: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \FlowerInfo.timestamp, ascending: true)],
        animation: .default)
    private var flowers: FetchedResults<FlowerInfo>
    
    @Published var session = AVCaptureSession()
    @Published var isFlashOn = false
    @Published var showInfoPopup = false
    @Published var moc: NSManagedObjectContext?
    @Published var mode: Mode = .diagnose
    
    private var output = AVCapturePhotoOutput()
    var api: APIService?
    @AppStorage("language") private var language = "en"
    
    override init() {
        super.init()
        setupCamera()
    }
    
    func setupCamera() {
        session.sessionPreset = .photo
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else { return }
        
        do {
            let input = try AVCaptureDeviceInput(device: camera)
            if session.canAddInput(input) { session.addInput(input) }
            if session.canAddOutput(output) { session.addOutput(output) }
        } catch {
            print("Ошибка настройки камеры: \(error.localizedDescription)")
        }
    }
    
    func startSession() {
        DispatchQueue.global(qos: .background).async {
            self.session.startRunning()
        }
    }
    
    func closeCamera() {
        session.stopRunning()
    }
    
    func takePhoto() {
        let settings = AVCapturePhotoSettings()
        settings.flashMode = isFlashOn ? .on : .off
        output.capturePhoto(with: settings, delegate: self)
    }
    
    func toggleFlash() {
        isFlashOn.toggle()
    }
    
    
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(), let image = UIImage(data: data) else { return }
        
        print("Фото сделано: \(image)")
        

        let img = image.jpegData(compressionQuality: 0.4)
        let docDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        
        let imgName = "\(UUID().uuidString).jpeg"
        let filePath = docDir.appendingPathComponent(imgName)
        
        do {
            try img?.write(to: filePath)
            print("Image saved")
        } catch {
            print("We cant save image")
            print(error.localizedDescription)
        }
        

        Task {
            print(image)
            if mode == .identify {
                let respData = await api?.getInfo(image: image, language: language)?.gptResult
                
                moc?.performAndWait {
                    guard let moc = moc else { return }
                    let newItem = FlowerInfo(context: moc)
                    

                    newItem.flowerShortDescription = respData?.shortDescription ?? ""
                    newItem.roomTemperature = respData?.roomTemperature ?? ""
                    newItem.roomLight = respData?.roomLight ?? ""
                    newItem.watering = respData?.watering ?? ""
                    newItem.height = respData?.height ?? ""
                    newItem.edibleParts = respData?.edibleParts ?? ""
                    newItem.flowerClass = respData?.class ?? ""
                    newItem.flowerFamily = respData?.family ?? ""
                    newItem.genus = respData?.genus ?? ""
                    newItem.kingdom = respData?.kingdom ?? ""
                    newItem.order = respData?.order ?? ""
                    newItem.phylum = respData?.phylum ?? ""
                    newItem.timestamp = Date()
                    
                    do {
                        try moc.save()
                    } catch {
                        print(error.localizedDescription)
                    }
                    
                }
                
            } else if mode == .diagnose {

            }
        }
    }
    
    enum Mode {
        case diagnose
        case identify
    }
}


struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) private var presentationMode

    func makeCoordinator() -> Coordinator {
        return Coordinator(self)
    }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
        config.filter = .images

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let provider = results.first?.itemProvider else { return }

            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { image, _ in
                    DispatchQueue.main.async {
                        self.parent.selectedImage = image as? UIImage
                    }
                }
            }
        }
    }
}


func hasRoundedCorners() -> Bool {
    let modelName = UIDevice.current.modelName
    
    let seModels = [
        "iPhone SE", "iPhone SE (2nd generation)", "iPhone SE (3rd generation)"
    ]
    
    return !seModels.contains(modelName)
}

extension UIDevice {
    var modelName: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        return identifier
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
            )
        return Path(path.cgPath)
    }
}
