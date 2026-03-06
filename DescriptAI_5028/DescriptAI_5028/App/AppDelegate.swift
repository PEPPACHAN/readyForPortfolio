








import Foundation
import SwiftUI
import ApphudSDK
import AppTrackingTransparency
import AdSupport


class AppDelegate: NSObject, UIApplicationDelegate {
    
    private let trackingRequestDelay: TimeInterval = 2.0
    private let apphudAPIKey = ""
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        setupHapticEngine()
        initializeApphudService()
        return true
    }
    
    private func initializeApphudService() {
        Apphud.start(apiKey: apphudAPIKey)
        
        let vendorID = UIDevice.current.identifierForVendor?.uuidString
        Apphud.setDeviceIdentifiers(idfa: nil, idfv: vendorID)
        
        requestTrackingPermission()
    }
    
    private func requestTrackingPermission() {
        guard #available(iOS 14.5, *) else { return }
        
        let delayTime = DispatchTime.now() + trackingRequestDelay
        DispatchQueue.main.asyncAfter(deadline: delayTime) { [weak self] in
            self?.performTrackingAuthorizationRequest()
        }
    }
    
    @available(iOS 14.5, *)
    private func performTrackingAuthorizationRequest() {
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
            print("User declined tracking permission")
            
        case .restricted:
            print("Tracking access is restricted on this device")
            
        case .notDetermined:
            print("Tracking permission status is not determined")
            
        @unknown default:
            print("Unknown tracking authorization status")
        }
    }
    
    private func setupHapticEngine() {
        let feedbackGenerator = UINotificationFeedbackGenerator()
        feedbackGenerator.prepare()
    }
}
