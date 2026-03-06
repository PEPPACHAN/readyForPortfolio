







import SwiftUI
import AVFoundation
import UIKit


final class AddQRVM {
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



final class QRScannerViewController: UIViewController {
    var captureSession: AVCaptureSession?
    var previewLayer: AVCaptureVideoPreviewLayer?
    var onFound: ((String) -> Void)?

    private var isScanning = true

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupSession()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    deinit {
        stopSession()
    }


    private func setupSession() {

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        self.configureSession()
                    } else {
                        self.showPermissionDenied()
                    }
                }
            }
        default:
            showPermissionDenied()
        }
    }

    private func configureSession() {
        let session = AVCaptureSession()
        session.sessionPreset = .high

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device) else {
            showConfigurationError()
            return
        }

        if session.canAddInput(input) {
            session.addInput(input)
        } else {
            showConfigurationError()
            return
        }

        let output = AVCaptureMetadataOutput()
        if session.canAddOutput(output) {
            session.addOutput(output)
            output.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            output.metadataObjectTypes = [.qr]
        } else {
            showConfigurationError()
            return
        }


        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        preview.frame = view.layer.bounds
        view.layer.insertSublayer(preview, at: 0)

        self.captureSession = session
        self.previewLayer = preview

        startSession()
    }

    private func startSession() {
        guard let session = captureSession, !session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            session.startRunning()
        }
    }

    private func stopSession() {
        guard let session = captureSession, session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            session.stopRunning()
        }
    }


    private func showPermissionDenied() {

        let label = UILabel()
        label.text = "Нет доступа к камере. Включите в настройках."
        label.textColor = .white
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func showConfigurationError() {
        let label = UILabel()
        label.text = "Не удалось инициализировать камеру"
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}


extension QRScannerViewController: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput,
                        didOutput metadataObjects: [AVMetadataObject],
                        from connection: AVCaptureConnection) {
        guard isScanning else { return }
        for metadata in metadataObjects {
            if let readable = metadata as? AVMetadataMachineReadableCodeObject,
               readable.type == .qr,
               let string = readable.stringValue,
               !string.isEmpty {
                isScanning = false

                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)

                stopSession()
                onFound?(string)
                break
            }
        }
    }
}


struct QRScannerView: UIViewControllerRepresentable {

    var onFound: (String) -> Void

    func makeUIViewController(context: Context) -> QRScannerViewController {
        let vc = QRScannerViewController()
        vc.onFound = { code in

            DispatchQueue.main.async {
                onFound(code)
            }
        }
        return vc
    }

    func updateUIViewController(_ uiViewController: QRScannerViewController, context: Context) {

    }

    static func dismantleUIViewController(_ uiViewController: QRScannerViewController, coordinator: ()) {
        uiViewController.captureSession?.stopRunning()
    }
}
