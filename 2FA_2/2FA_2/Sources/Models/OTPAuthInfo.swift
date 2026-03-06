







import Foundation

struct OTPAuthInfo {
    let type: String
    let label: String
    let secret: String
    let issuer: String?
    let digits: Int
    let period: Int
}
