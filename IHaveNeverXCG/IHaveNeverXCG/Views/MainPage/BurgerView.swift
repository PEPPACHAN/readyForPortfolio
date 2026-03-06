






import SwiftUI
import StoreKit
import ApphudSDK

struct BurgerView: View {
    private let languagesArray = ["en", "de", "ru", "fr", "it", "fi", "es", "pt-PT"]
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \CustomCards.id, ascending: false)],
        animation: .default)
    private var cardsData: FetchedResults<CustomCards>
    
    @EnvironmentObject var purchaseManager: PurchaseManager
    
    @State private var retryTimer: Timer? = nil
    
    @AppStorage("language") private var language: String = ""
    @Binding var isActive: Bool
    @Binding var burgerShowing: Bool
    let screen = UIScreen.main.bounds
    
    var body: some View {
        VStack(alignment: .leading, spacing: 39){
            Image(systemName: "xmark")
                .foregroundStyle(Color.init(red: 222/255, green: 222/255, blue: 222/255))
                .font(.title)
                .bold()
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, 45)
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        burgerShowing.toggle()
                        isActive = false
                    }
                }
            Button(action: {
                Task {
                    do{
                        try await AppStore.sync()
                    } catch {
                        print(error)
                    }
                }
            }, label: {
                Text("restorePurchases".changeLocale(lang: language))
                    .frame(maxWidth: 300, alignment: .leading)
            })
            
            Button(action: {
                if let url = URL(string: "Privacy-Policy") {
                    UIApplication.shared.open(url)
                }
            }, label: {
                Text("privacyPolicy".changeLocale(lang: language))
                    .frame(maxWidth: 300, alignment: .leading)
                    .multilineTextAlignment(.leading)
            })
            
            Button(action: {
                if let url = URL(string: "mailto:support@example.com") {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
            }, label: {
                Text("contactUs".changeLocale(lang: language))
                    .frame(maxWidth: 300, alignment: .leading)
            })
            
            HStack{
                Text("language".changeLocale(lang: language))
                    .overlay(alignment: .topTrailing) {
                        Text(
                            language == "de" ? "GE" :
                                language == "en" ? "ENG" :
                                language == "ru" ? "RU":
                                language == "fr" ? "FR":
                                language == "it" ? "IT":
                                language == "fi" ? "FI":
                                language == "es" ? "ES":
                                language == "pt-PT" ? "PT"
                                : "???"
                        )
                        .offset(x: 35, y: -5)
                        .font(.custom("inter", size: 12.96))
                        .fontWeight(.semibold)
                        .foregroundStyle(
                            LinearGradient(colors: [
                                Color.init(red: 42/255, green: 15/255, blue: 118/255),
                                Color.init(red: 78/255, green: 28/255, blue: 220/255)
                            ], startPoint: .top, endPoint: .bottom)
                        )
                    }
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .foregroundStyle(Color.init(red: 197/255, green: 197/255, blue: 197/255))
                    .rotationEffect(.degrees(isActive ? -180: 0))
            }
            .background(Color.white)
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    self.isActive.toggle()
                }
            }
            .padding(.trailing, 45)
            
            if isActive {
                moreLanguages()
                    .frame(height: screen.height/2.8)
            }
            
            Spacer()
        }
        .overlay(alignment: .bottomLeading) {
            HStack {

                Image("crown")
                Text(purchaseManager.hasPremium ? "premiumActivated".changeLocale(lang: language) : "noPremiumAccess".changeLocale(lang: language))
                    .foregroundStyle(
                        LinearGradient(colors: [
                            Color.init(red: 42/255, green: 15/255, blue: 118/255),
                            Color.init(red: 78/255, green: 28/255, blue: 220/255)
                        ], startPoint: .top, endPoint: .bottom)
                    )
                    .font(.custom("inter", size: 18.45))
                    .fontWeight(.medium)
            }
            .onTapGesture {
                if !purchaseManager.hasPremium {
                    Task {
                        do {
                            try await purchaseManager.loadProducts(paywall: .premium)
                            purchaseManager.isPurchasedShow = true
                        } catch {
                            print(error.localizedDescription)
                        }
                    }
                }
                burgerShowing = false
            }
        }
        .onAppear{
            purchaseManager.checkPremium()
        }
        .onDisappear{
            isActive = false
        }
        .font(.custom("inter", size: 21.36))
        .fontWeight(.bold)
        .foregroundStyle(Color.black)
        .padding([.top, .horizontal], 36)
    }
}

extension BurgerView {
    func moreLanguages() -> some View {

        ScrollView{
            VStack(spacing: 27){
                ForEach(languagesArray, id: \.self) { item in
                    HStack{
                        Text(
                            item == "de" ? "German" :
                                item == "en" ? "English" :
                                item == "ru" ? "Russian":
                                item == "fr" ? "French":
                                item == "it" ? "Italian":
                                item == "fi" ? "Finnish":
                                item == "es" ? "Spanish":
                                item == "pt-PT" ? "Portuguese"
                            : "???"
                        )
                        .font(.custom("inter", size: 17.7))
                        .fontWeight(.medium)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        Spacer()
                        Image(systemName: item == language ? "checkmark.circle.fill" : "circle.fill")
                            .font(.system(size: 21.82))
                            .foregroundStyle( item != language ?
                                              Color.init(red: 242/255, green: 242/255, blue: 242/255) :
                                                Color.white,
                                              LinearGradient(colors: [
                                                Color.init(red: 42/255, green: 15/255, blue: 118/255),
                                                Color.init(red: 78/255, green: 28/255, blue: 220/255)
                                              ], startPoint: .top, endPoint: .bottom)
                            )
                            .padding(.trailing, 45)
                    }
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)){
                            if item != language {
                                language = item
                                if !cardsData.isEmpty {
                                    translating()
                                }
                                self.isActive.toggle()
                                loadDataWithRetry(lang: language)
                                GameInfo.shared.categoryName.removeAll()
                                GameInfo.shared.categoryNameEn.removeAll()
                                GameInfo.shared.gameData.removeAll()
                                GameInfo.shared.selectedIndex.removeAll()
                                burgerShowing.toggle()
                                print(language)
                            }
                        }
                    }
                }
            }
        }
    }
}

extension BurgerView {
    private func loadDataWithRetry(lang: String) {

        APIService.shared.fetchData = nil
        APIService.shared.modes.removeAll()
        if APIService.shared.modes.isEmpty {
            APIService.shared.fetchAll(lang: language != "pt-PT" ? language: "pt")
            retryTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
                if APIService.shared.modes.isEmpty {
                    APIService.shared.fetchAll(lang: language != "pt-PT" ? language: "pt")
                } else {
                    retryTimer?.invalidate()
                }
            }
        }
    }
    
    private func translating() {
        APIService.shared.isTranslating = true
        cardsData.forEach({ item in
            do {
                let arr = try JSONSerialization.jsonObject(with: item.cardsArray ?? Data("[]".utf8)) as? [String] ?? []
                var changeArr: [String] = []
                
                for index in 0..<arr.count {
                    changeArr.append(arr[index].replacingOccurrences(of: "\n", with: "").replacingOccurrences(of: "\"", with: "'"))
                }
                print(arr)
                
                APIService.shared.translateAI(lang: language, data: arr, count: arr.count) { result in
                    switch result {
                    case .success(let success):
                        guard let data = success.candidates.first?.content.parts.first?.text.components(separatedBy: "---") else { return }
                        var changeData: [String] = []
                        
                        for index in 0..<data.count {
                            changeData.append(data[index].replacingOccurrences(of: "\n", with: "").replacingOccurrences(of: "\"", with: "'"))
                        }
                        print(data)
                        print(changeData)
                        viewContext.performAndWait {
                            do {
                                item.cardsArray = try JSONSerialization.data(withJSONObject: Array(changeData), options: [])
                                
                                try viewContext.save()
                                
                                APIService.shared.isTranslating = false
                                
                            } catch {
                                print(error.localizedDescription)
                            }
                        }
                        
                    case .failure(let error):
                        print(error.localizedDescription)
                        
                    }
                    
                }
            } catch {
                print("nod: \(error.localizedDescription)")
            }
        })
        
    }
}

#Preview {
    MainPageView()
}
