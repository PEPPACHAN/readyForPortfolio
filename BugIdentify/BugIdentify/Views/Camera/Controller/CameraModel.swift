
import Foundation
import SwiftUI

func fillModel(history: HistoryDB) -> ScanResult {
    
    let spec = Specifications(adultSize: history.adultSize ?? "", colors: history.colors ?? "", livingEnvironment: history.livingEnv ?? "")
    let facts = (history.interesting as? Set<Interesting>) ?? []
    let questions = (history.questions as? Set<Questions>) ?? []
    let photos = (history.photos as? Set<Photos>) ?? []
    let effects = (history.effect as? Set<Effect>) ?? []
    var img: UIImage? = nil
    if let data = history.img {
        img = UIImage(data: data)
    }
    
    
    return ScanResult(
        name: history.titleBug ?? "",
        bugClass: history.bugClass ?? "",
        scanImage: img,
        isHarmfulForHuman: history.humHarm ?? "",
        isHarmfulForPlant: history.plantHarm ?? "",
        photos: photos.map({ $0.image ?? "" }),
        spec: spec,
        facts: facts.map({ Facts(title: $0.name ?? "", description: $0.descr ?? "")}),
        lifeCycle: history.lifeCycle ?? "",
        appearance: history.appearance ?? "",
        description: history.descr ?? "",
        wonders: history.wonders ?? "",
        popularQuestions: questions.map({ Facts(title: $0.name ?? "", description: $0.descr ?? "")}),
        effect: effects.map({ Facts(title: $0.name ?? "", description: $0.descr ?? "") }),
        whereToFind: history.whereToFind ?? ""
    )
}

struct ScanResult: Identifiable {
    var id: UUID = UUID()
    var name: String
    var bugClass: String
    var scanImage: UIImage?
    var isHarmfulForHuman: String
    var isHarmfulForPlant: String
    var photos: [String]
    var spec: Specifications
    var facts: [Facts]
    var lifeCycle: String
    var appearance: String
    var description: String
    var wonders: String
    var popularQuestions: [Facts]
    var effect: [Facts]
    var whereToFind: String
}
struct Specifications: Identifiable {
    var id: UUID = UUID()
    var adultSize: String
    var colors: String
    var livingEnvironment: String
}
struct Facts: Identifiable, Hashable {
    var id: UUID = UUID()
    var title: String
    var description: String
}
struct LifeCycle: Identifiable, Hashable {
    var id: UUID = UUID()
    var title: String
    var description: String
}
