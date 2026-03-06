







import SwiftUI
import ApphudSDK
import AppTrackingTransparency
import AdSupport

class AppDelegate: NSObject, UIApplicationDelegate {
    
    @AppStorage("UID") private var UID: String?
    @AppStorage("bearerToken") private var bearer: String?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        initializeHapticEngine()
        setupApphudIntegration()
        return true
    }
    

    private func setupApphudIntegration() {

        guard let deviceID = UIDevice.current.identifierForVendor?.uuidString else { return }
        Apphud.setDeviceIdentifiers(idfa: nil, idfv: deviceID)
        Task {
            if UID == nil || UID == "" {
                try await APIService.shared.registerUser(apphudId: deviceID) { res in
                    self.UID = res.id
                    print("uid: \(self.UID)")
                    Task {
                        self.bearer = try await APIService.shared.authorizeUser(userId: res.id).access_token
                        print("bearer: \(self.bearer)")
                    }
                }
                
            } else {
                Task {
                    print("uid: \(self.UID)")
                    self.bearer = try await APIService.shared.authorizeUser(userId: UID!).access_token
                    print("bearer: \(self.bearer)")
                }
            }
        }
        
        requestTrackingPermission()
    }
    

    private func requestTrackingPermission() {
        guard #available(iOS 14.5, *) else { return }
        
        let delay: TimeInterval = 2.0
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.requestATTAuthorization()
        }
    }
    
    @available(iOS 14.5, *)
    private func requestATTAuthorization() {
        ATTrackingManager.requestTrackingAuthorization { [weak self] authorizationStatus in
            self?.handleTrackingAuthorizationResult(authorizationStatus)
        }
    }
    
    @available(iOS 14.5, *)
    private func handleTrackingAuthorizationResult(_ status: ATTrackingManager.AuthorizationStatus) {
        switch status {
        case .authorized:
            let advertisingID = ASIdentifierManager.shared().advertisingIdentifier.uuidString
            let vendorID = UIDevice.current.identifierForVendor?.uuidString
            Apphud.setDeviceIdentifiers(idfa: advertisingID, idfv: vendorID)
            
        case .denied:
            debugPrint("Пользователь отклонил запрос на отслеживание")
            
        case .restricted:
            debugPrint("Отслеживание ограничено системными настройками")
            
        case .notDetermined:
            debugPrint("Статус отслеживания не определен")
            
        @unknown default:
            debugPrint("Неизвестный статус авторизации отслеживания")
        }
    }
    

    private func initializeHapticEngine() {
        let hapticGenerator = UINotificationFeedbackGenerator()
        hapticGenerator.prepare()
    }
}
