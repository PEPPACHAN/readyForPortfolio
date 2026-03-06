






import Foundation
import StoreKit
import ApphudSDK
import SwiftUI


final class GameInfo: ObservableObject {
    static let shared = GameInfo()
    
    @Published var gameData: [String] = []
    @Published var selectedIndex: [Int] = []
    @Published var categoryName: [String] = []
    @Published var categoryNameEn: [String] = []
    @Published var indexArray: [Int] = []
    @Published var isGameStarted: Bool = false
    @Published var cardsCount: [String: Int] = [:]
    
    func addData(_ data: [AppCard], name: String, nameEn: String) {

        var index = gameData.count
        var index2 = 0
        print(index)
        data.forEach { item in
            gameData.append(item.appCardTextValue)
            categoryName.append(name)
            categoryNameEn.append(nameEn)
            indexArray.append(index)
            index += 1
            index2 += 1
        }
        cardsCount[name] = index2 < 100 ? index2*10: index2
    }
    
    func removeData(_ data: [AppCard], name: String, nameEn: String) {


        data.forEach { item in
            gameData.removeAll(where: { $0 == item.appCardTextValue })
            categoryName.removeAll(where: { $0 == name })
            categoryNameEn.removeAll(where: { $0 == nameEn })
            indexArray.removeLast()
        }
        cardsCount.removeValue(forKey: name)
    }
    
    func addAIData(_ data: [String], name: String, nameEn: String) {

        var index = gameData.count
        var index2 = 0
        print(data.count, index)
        data.forEach { item in
            gameData.append(item)
            categoryName.append(name)
            categoryNameEn.append(nameEn+".")
            indexArray.append(index)
            index += 1
            index2 += 1
        }
        cardsCount[name] = index2
    }
    
    func removeAIData(_ data: [String], name: String, nameEn: String) {

        data.forEach { item in
            gameData.removeAll(where: { $0 == item })
            categoryName.removeAll(where: { $0 == name })
            categoryNameEn.removeAll(where: { $0 == nameEn+"." })
            indexArray.removeLast()
        }
        cardsCount.removeValue(forKey: name)
    }
    
    func startGame() {
        self.indexArray = indexArray.shuffled()
        isGameStarted = true
    }
}



@MainActor
final class PurchaseManager: ObservableObject {
    @AppStorage("wasShown") var wasShown: Bool = false
    
    static let shared = PurchaseManager()
    
    @Published var choice: ApphudProduct?
    @Published var isPurchasedShow: Bool = false
    
    @Published private(set) var products: [ApphudProduct] = []
    @Published private(set) var paywall: ApphudPaywall?
    @Published var hasPremium: Bool = false
    
    init() {
        checkPremium()









    }
    



    
    enum PaywallIds: String {
        case onboard = "2"
        case premium = "1"
    }
    func loadProducts(paywall ids: PaywallIds) async throws {

        if let wall = await Apphud.paywall(ids.rawValue) {
            self.paywall = wall
            print(wall)
        }
        
        guard let paywall = paywall else { return }
        

        self.products = paywall.products.sorted {
            guard let price1 = $0.skProduct?.price, let price2 = $1.skProduct?.price else { return false }
            return price1.compare(price2) == .orderedDescending
        }
        print(products)
        if let prod = products.first {
            choice = prod
        }

        Apphud.paywallShown(paywall)
        print("Paywall \(paywall.identifier) was shawn")
    }
    
    func purchase() {
        guard let choice = choice else {
            print("No choice")
            return
        }
        Apphud.purchase(choice) { result in
           if let subscription = result.subscription, subscription.isActive(){
               print("Subscribtion succsesfully purchased")
               self.paywallClose()
           } else {
              print("Purchased failed")
           }
        }
    }
    
    func restore() {
        Apphud.restorePurchases { [weak self] _, _, _ in
            guard let self = self else { return }
            if Apphud.hasActiveSubscription() {
                self.paywallClose()
                print("restored")
            } else {
                hasPremium = false
                print("didnt resore")
            }
        }
    }
    
    func checkPremium() {
        hasPremium = Apphud.hasPremiumAccess()
    }
    
    func paywallClose() {
        guard let paywall = paywall else { return }
        Apphud.paywallClosed(paywall)
        products = []
        self.paywall = nil
        self.checkPremium()
        self.wasShown = true
        self.isPurchasedShow = false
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
