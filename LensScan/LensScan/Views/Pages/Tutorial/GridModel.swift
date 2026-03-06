





import UIKit
protocol Trialable {
    var hasTrial: Bool { get }
    var rawValue: String { get }
    var loadingImage: UIImage { get }
    var resultImage: UIImage { get }
    var image: UIImage { get }
    
}
enum TutorialModelGrid1: String,CaseIterable,Trialable {
    case rome
    case butterfly
    case blackcar
    case dandelion
    case egypt
    case accesory
    case blackcar2
    case pinkflowers
    case porche
    case trialCat
    case trialFood
    var hasTrial: Bool {
        switch self {
        case .trialCat,.trialFood,.porche:
            true
        default:
            false
        }
    }
    var loadingImage: UIImage {
        switch self {
        case .trialCat:
                .trialcatload
        case .trialFood:
                .trialfooddown
        default:
                .trialporchedownload
        }
    }
    var resultImage: UIImage {
        switch self {
        case .trialCat:
                .catloaded
        case .trialFood:
                .foodloaded
        default:
                .porscheloaded
        }
    }
    var image: UIImage {
        switch self {
        case .rome:
                ._1Grid161124179
        case .butterfly:
                ._1Grid161124176
        case .blackcar:
                ._1Grid161124177
        case .dandelion:
                ._1Grid161124183
        case .egypt:
                ._1Grid1611241791
        case .accesory:
                ._1Grid1611241761
        case .blackcar2:
                ._1Grid161124177
        case .pinkflowers:
                ._1Grid161124173
        case .porche:
                ._1Grid161124184
        case .trialCat:
                ._1Grid1611241731
        case .trialFood:
                ._1Grid1611241841
        }
    }
    
}
enum TutorialModelGrid2:  String,CaseIterable ,Trialable {
    case threeplant
    case salmondish
    case dogwithflower
    case plantbicycle
    case salmondish2
    case butterflyontheorange
    case pinkkalla
    case dandelion
    case lamps
    case trialJewlry
    case trialImac
    case trialPpinkrose
    var hasTrial: Bool {
        switch self {
        case .trialJewlry,.trialImac,.trialPpinkrose:
            true
        default:
            false
        }
    }
    var loadingImage: UIImage {
        switch self {
        case .trialJewlry:
                .trialjdown
        case .trialImac:
                .trialmacdown
        default:
                .trialrosedown
            
        }
    }
    var resultImage: UIImage {
        switch self {
        case .trialJewlry:
                .jewlloaded
        case .trialImac:
                .macloaded
        default:
                .roseloaded
            
        }
    }
    var image: UIImage {
        switch self {
        case .threeplant:
                ._2Grid161124185
        case .salmondish:
                ._2Grid161124183
        case .dogwithflower:
                ._2Grid161124178
        case .plantbicycle:
                ._2Grid1611241851
        case .salmondish2:
                ._2Grid161124183
        case .butterflyontheorange:
                ._2Grid1611241781
        case .pinkkalla:
                ._2Grid161124186
        case .dandelion:
                ._2Grid161124182
        case .lamps:
                ._2Grid161124174
        case .trialJewlry:
                ._2Grid1611241861
        case .trialImac:
                ._2Grid1611241821
        case .trialPpinkrose:
                ._2Grid1611241741
        }
    }
}
enum TutorialModelGrid3: String,CaseIterable ,Trialable {
    case plantbicycle
    case frog
    case moscowcity
    case paris
    case lotus
    case bee
    case singleplant
    case dandelion
    case trialParis
    case trialButterfly
    var hasTrial: Bool {
        switch self {
        case .trialParis,.trialButterfly:
            true
        default:
            false
        }
    }
    var loadingImage: UIImage {
        switch self {

        case .trialParis:
                .trialparisdown
        default:
                .trialbutterdown
            
        }
    }
    var resultImage: UIImage {
        switch self {

        case .trialParis:
                .parisloaded
        default:
                .butterfloaded
            
        }
    }
    var image: UIImage {
        switch self {
        case .plantbicycle:
                ._3Grid161124184
        case .frog:
                ._3Grid1611241841
        case .moscowcity:
                ._3Grid161124186
        case .paris:
                ._3Grid1611241842
        case .lotus:
                ._3Grid1611241843
        case .bee:
                ._3Grid1611241861
        case .singleplant:
                ._3Grid161124185
        case .dandelion:
                ._3Grid161124175
        case .trialParis:
                ._3Grid1611241851
        case .trialButterfly:
                ._3Grid1611241751
        }
    }
}





import Foundation


struct TrialScanResultModel: Codable {
    let title, objectType: Description
    let parameterValue, firstparameterValue: String
    let parameterType, firstparameterType: Description
    let description: Description
    let links: [Link]
    let interestingFacts: [Description]
}


struct Description: Codable {
    let en, ru, de, it: String
    let fr, es: String
    func getLocalizableDescription() -> String {
      
            let ident = Locale.current.languageCode ?? "en"
        print("current ident: ", ident)
        switch ident {
       
        case "ru":
            return self.ru
        case "de":
            return self.de
        case "it":
            return self.it
        case "fr":
            return self.fr
        case "es":
            return self.es
        default:
            return self.en
            
        }

    }
}


struct Link: Codable {
    let imageURL: String
    let websiteURL: String
    let websiteTitle: String

    enum CodingKeys: String, CodingKey {
        case imageURL = "imageUrl"
        case websiteURL = "websiteUrl"
        case websiteTitle
    }
}
