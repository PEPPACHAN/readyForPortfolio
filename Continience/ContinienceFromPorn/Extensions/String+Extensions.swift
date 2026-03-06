






import Foundation
import SwiftUI

extension String {
    
    static var lang: String = "en"
    
    func localizedPlural(_ count: Int, lang: String) -> String {

        guard let path = Bundle.main.path(forResource: lang, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return "\(self) couldn't be found in Localizable.stringsdict for language \(lang)"
        }
        let formatString = NSLocalizedString(self, tableName: nil, bundle: bundle, value: self, comment: "\(self) couldn't be found in Localizable.stringsdict")
        return String.localizedStringWithFormat(formatString, count)
    }
    
    func changeLocale(lang: String) -> String {
        guard let path = Bundle.main.path(forResource: lang, ofType: "lproj") else {
            print("localization path error")
            return ""
        }
        guard let bundle = Bundle(path: path) else {
            print("Failed to load bundle for \(lang)")
            return ""
        }
        
        return NSLocalizedString(self, tableName: nil, bundle: bundle, value: "", comment: "")
    }
    
    func capitalizeFirstLetter() -> String {

        guard let first = self.first else { return self }
        return first.uppercased() + self.dropFirst().lowercased()
    }
}
