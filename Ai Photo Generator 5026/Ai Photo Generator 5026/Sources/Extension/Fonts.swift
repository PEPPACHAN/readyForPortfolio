






import Foundation
import SwiftUI


extension Font {
    static func inTight(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let fontName = fontNameForWeight(weight)
        return .custom(fontName, size: size)
    }
    
    private static func fontNameForWeight(_ weight: Font.Weight) -> String {
        switch weight {
        case .ultraLight, .thin:
            return "InterTight-Thin"
        case .light:
            return "InterTight-Light"
        case .regular:
            return "InterTight-Regular"
        case .medium:
            return "InterTight-Medium"
        case .semibold:
            return "InterTight-SemiBold"
        case .bold:
            return "InterTight-Bold"
        case .heavy, .black:
            return "InterTight-Black"
        default:
            return "InterTight-Regular"
        }
    }
}
