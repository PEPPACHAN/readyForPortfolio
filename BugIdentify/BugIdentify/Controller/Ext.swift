import SwiftUI

extension CGFloat {
    static var size: CGRect {
        return UIScreen.main.bounds
    }
    
}

extension Font {
    static func geologica(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let res: Font
        let cus = custom("Geologica", size: size)
        let weight: Font.Weight = weight
        
        res = cus.weight(weight)
        return res
    }
    
    static func inter(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let res: Font
        let cus = custom("inter", size: size)
        let weight: Font.Weight = weight
        
        res = cus.weight(weight)
        return res
    }
    
}

extension String {
    
    func firstUp() -> String {
        guard let first = self.first else { return self }
        return first.uppercased() + self.dropFirst().lowercased()
    }
    
    static var lg: String = "en"
    
    static func changeLG(lang: String = "en") {
        String.lg = lang
        UserDefaults.standard.set([lang], forKey: "AppleLanguages")
    }
    
    func translate() -> String {
        guard let path = Bundle.main.path(forResource: String.lg, ofType: "lproj") else {
            print("loc error")
            return ""
        }
        guard let bundle = Bundle(path: path) else {
            print("load bundle error for \(String.lg)")
            return ""
        }
        
        return NSLocalizedString(self, tableName: nil, bundle: bundle, value: "", comment: "")
    }
    
}

extension Date {
    private func isToday() -> Bool {
        Calendar.current.isDateInToday(self)
    }
        
    func formattedChatDate() -> String {
        if self.isToday() {
            return "Today"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "d MMM"
            return formatter.string(from: self)
        }
    }
    
    func formattedTime() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: self)
    }
}

struct ShapeCorners: Shape {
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
