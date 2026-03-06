






import Foundation




struct plantInfo: Codable {
    let gptResult: GPTResult
    
    enum CodingKeys: String, CodingKey {
        case gptResult = "gpt_result"
    }
}


struct GPTResult: Codable {
    let shortDescription: String
    let roomTemperature: String
    let roomLight: String
    let watering: String
    let height: String
    let edibleParts: String
    let `class`: String
    let family: String
    let genus: String
    let kingdom: String
    let order: String
    let phylum: String
    
    enum CodingKeys: String, CodingKey {
        case shortDescription = "shortDescription"
        case roomTemperature = "roomTemperature"
        case roomLight = "roomLight"
        case watering = "watering"
        case height = "height"
        case edibleParts = "edibleParts"
        case `class` = "class"
        case family = "family"
        case genus = "genus"
        case kingdom = "kingdom"
        case order = "order"
        case phylum = "phylum"
    }
}
