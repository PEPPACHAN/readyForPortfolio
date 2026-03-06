






import Foundation


struct EffectCategory: Codable, Identifiable, Hashable {
    let id: Int
    let title: String?
    let preview: String?
    let effects: [Effect]
}


struct Effect: Codable, Identifiable, Hashable {
    let id: Int
    let title: String?
    let preview: String
    let previewProduction: String
    let previewBefore: String?
    let gender: String?
    let prompt: String?
    let isEnabled: Bool
}
