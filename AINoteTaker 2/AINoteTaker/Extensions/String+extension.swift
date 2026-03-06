






import Foundation

extension String {
    func changeLocale(lang: String) -> String{

        guard let path = Bundle.main.path(forResource: lang, ofType: "lproj") else { print("localization path error"); return "" }
        let bundle = Bundle(path: path)
        
        return NSLocalizedString(self, tableName: nil, bundle: bundle!, value: "", comment: "")
    }
}
