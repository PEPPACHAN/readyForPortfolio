






import Foundation

struct VideoData: Codable {
    let videoURL: String
    
    enum CodingKeys: String, CodingKey {
        case videoURL = "video_url"
    }
}
