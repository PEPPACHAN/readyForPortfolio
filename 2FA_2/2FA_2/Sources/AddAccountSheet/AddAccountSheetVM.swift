







import Foundation
import SwiftUI
import Combine
import PhotosUI
import Photos
import Vision
import CoreImage


final class AddAccountSheetVM: ObservableObject {
    
    @Published var selectedItem: PhotosPickerItem?
    @Published var selectedImageData: Data?
    @Published var qrCode: String?
    @Published var isShowPicker = false
    
    func requestPhotoLibraryAccess() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        
        switch status {
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { newStatus in
                DispatchQueue.main.async {

                }
            }
        case .denied, .restricted:

            break
        case .authorized, .limited:

            break
        @unknown default:
            break
        }
    }
    
    func detectQRCode(in image: UIImage) {

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            

            guard let sourceCGImage = image.cgImage else {
                print("Ошибка: Не удалось получить CGImage из UIImage")
                DispatchQueue.main.async {
                    self.qrCode = nil
                }
                return
            }
            

            var ciImage = CIImage(cgImage: sourceCGImage)
            

            if image.imageOrientation != .up {
                let transform: CGAffineTransform
                switch image.imageOrientation {
                case .down:
                    transform = CGAffineTransform(translationX: ciImage.extent.width, y: ciImage.extent.height)
                        .rotated(by: .pi)
                case .left:
                    transform = CGAffineTransform(translationX: ciImage.extent.height, y: 0)
                        .rotated(by: .pi / 2)
                case .right:
                    transform = CGAffineTransform(translationX: 0, y: ciImage.extent.width)
                        .rotated(by: -.pi / 2)
                default:
                    transform = .identity
                }
                ciImage = ciImage.transformed(by: transform)
            }
            

            let maxDimension: CGFloat = 2048
            let extent = ciImage.extent
            let maxSize = max(extent.width, extent.height)
            
            if maxSize > maxDimension {
                let scale = maxDimension / maxSize
                let transform = CGAffineTransform(scaleX: scale, y: scale)
                ciImage = ciImage.transformed(by: transform)
            }
            

            let context = CIContext(options: [
                .workingColorSpace: NSNull(),
                .outputColorSpace: CGColorSpaceCreateDeviceRGB()
            ])
            
            guard let finalCGImage = context.createCGImage(ciImage, from: ciImage.extent) else {
                print("Ошибка: Не удалось создать CGImage через CIContext")
                DispatchQueue.main.async {
                    self.qrCode = nil
                }
                return
            }
            

            guard finalCGImage.width > 0 && finalCGImage.height > 0,
                  finalCGImage.colorSpace != nil else {
                print("Ошибка: Изображение некорректно")
                DispatchQueue.main.async {
                    self.qrCode = nil
                }
                return
            }
            

            let request = VNDetectBarcodesRequest { [weak self] request, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("Ошибка при распознавании QR-кода: \(error.localizedDescription)")
                    DispatchQueue.main.async {
                        self.qrCode = nil
                    }
                    return
                }
                
                guard let results = request.results as? [VNBarcodeObservation] else {
                    DispatchQueue.main.async {
                        self.qrCode = nil
                    }
                    return
                }
                
                if let first = results.first(where: { $0.payloadStringValue != nil }) {
                    DispatchQueue.main.async {
                        self.qrCode = first.payloadStringValue
                    }
                } else {
                    DispatchQueue.main.async {
                        self.qrCode = nil
                    }
                }
            }
            

            request.symbologies = [.QR]
            

            let handler = VNImageRequestHandler(cgImage: finalCGImage, orientation: .up, options: [:])
            

            do {
                try handler.perform([request])
            } catch {
                print("Ошибка при выполнении Vision запроса: \(error.localizedDescription)")
                print("  - Код ошибки: \((error as NSError).code)")
                print("  - Примечание: Ошибка может возникать на симуляторе. Попробуйте на реальном устройстве.")
                DispatchQueue.main.async {
                    self.qrCode = nil
                }
            }
        }
    }
    
    func parseOTPAuth(url: String) -> OTPAuthInfo? {

        guard url.lowercased().hasPrefix("otpauth:
            print("URL не является otpauth: \(url)")
            return nil
        }
        

        guard let components = URLComponents(string: url) else {
            print("Не удалось разобрать URL: \(url)")
            return nil
        }
        

        guard components.scheme?.lowercased() == "otpauth" else {
            print("Неправильная схема URL: \(components.scheme ?? "nil")")
            return nil
        }
        

        guard let host = components.host?.lowercased(), 
              host == "totp" || host == "hotp" else {
            print("Неправильный тип OTP: \(components.host ?? "nil")")
            return nil
        }
        

        var label = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        

        var queryItems: [String: String] = [:]
        components.queryItems?.forEach { item in

            queryItems[item.name.lowercased()] = item.value
        }
        

        guard let secret = queryItems["secret"], !secret.isEmpty else {
            print("Секретный ключ отсутствует в URL")
            return nil
        }
        

        let issuer = queryItems["issuer"]
        let digits = Int(queryItems["digits"] ?? "6") ?? 6
        let period = Int(queryItems["period"] ?? "30") ?? 30
        

        if label.isEmpty, let issuerValue = issuer {
            label = issuerValue
        }
        

        if label.isEmpty {
            label = "Unknown"
        }
        
        return OTPAuthInfo(
            type: host,
            label: label,
            secret: secret,
            issuer: issuer,
            digits: digits,
            period: period
        )
    }
    
}

enum AddAccountButtons: String, CaseIterable {
    case scan = "QR Scan"
    case photo = "via Photos"
    case manual = "Manually"
    
    var image: Image {
        switch self {
        case .scan: return Image(.scanner)
        case .photo: return Image(.gallery)
        case .manual: return Image(.textSelection)
        }
    }
}
