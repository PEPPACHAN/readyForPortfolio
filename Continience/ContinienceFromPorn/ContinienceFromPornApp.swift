






import SwiftUI
import ApphudSDK
import Adapty

@main
struct ContinienceFromPornApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var videoLoadingManager = VideoLoadingManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {

                    videoLoadingManager.startLoadingVideos()
                    
                    Task {
                        do {
                            let profile = try await Adapty.getProfile()
                            print("\nprofile: ", profile)
                            print("premium: ", profile.accessLevels["premium"]?.isActive ?? false)
                            let result = profile.accessLevels["premium"]?.isActive ?? false
                            UserDefaults.standard.set(result, forKey: "haspro")
                        } catch {
                            print("Has prem error: ", error.localizedDescription)
                        }
                    }
                }
        }
    }
}

