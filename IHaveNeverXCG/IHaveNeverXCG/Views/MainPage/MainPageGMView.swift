






import SwiftUI
import ApphudSDK

struct MainPageGMView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject var purchaseManager: PurchaseManager

    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \CustomCards.id, ascending: false)],
        animation: .default)
    private var cardsData: FetchedResults<CustomCards>
    

    @StateObject private var apiData = APIService.shared
    @StateObject private var gameInfo = GameInfo.shared
    @Binding var selectedInfo: Int?
    @AppStorage("NewItemCount") private var newItemCount = 0
    @AppStorage("language") private var language = ""
    private let screen = UIScreen.main.bounds
    private let freeAccess = ["Manly", "Girls"]
    
    @State private var isDelete: Int?
    @State private var deleteOffset: CGFloat = .zero
    @State private var deleteOffset2: CGFloat = .zero
    @State private var deleteDone: Bool = false
    
    var body: some View {
        ScrollView{
            Group{
                if purchaseManager.hasPremium {

                    

                    ForEach(cardsData.indices, id: \.self) { index in
                        aiPlatesView(index: index)
                    }
                    platesSort(sort: nil)
                } else {

                    HStack{
                        Text("freePacks".changeLocale(lang: language))
                            .foregroundStyle(.white)
                            .font(.custom("inter", size: 13))
                            .fontWeight(.semibold)
                            .padding(.horizontal, 14.41)
                            .padding(.vertical, 9.25)
                            .background(
                                LinearGradient(colors: [
                                    Color.init(red: 42/255, green: 15/255, blue: 118/255),
                                    Color.init(red: 78/255, green: 28/255, blue: 220/255)
                                ], startPoint: .top, endPoint: .bottom)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 29))
                            .padding(.horizontal, 14)
                        Spacer()
                    }
                    .padding(.bottom, 10)
                    
                    platesSort(sort: true)
                    
                    HStack{
                        Text("premiumPacks".changeLocale(lang: language))
                            .foregroundStyle(.white)
                            .font(.custom("inter", size: 13))
                            .fontWeight(.semibold)
                            .padding(.horizontal, 14.41)
                            .padding(.vertical, 9.25)
                            .background(
                                LinearGradient(colors: [
                                    Color.init(red: 42/255, green: 15/255, blue: 118/255),
                                    Color.init(red: 78/255, green: 28/255, blue: 220/255)
                                ], startPoint: .top, endPoint: .bottom)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 29))
                        Spacer()
                        Image("iconLock")
                            .resizable()
                            .frame(width: 28.02, height: 28.02)
                    }
                    .padding(.bottom, 10)
                    .padding(.horizontal, 14)
                    .padding(.top, 14.33)
                    
                    ForEach(cardsData.indices, id: \.self) { index in
                        aiPlatesView(index: index)
                    }
                    platesSort(sort: false)
                }
            }
            .padding(.bottom, !gameInfo.selectedIndex.isEmpty ? screen.height/9 : 0)
        }
        .onAppear {
            purchaseManager.checkPremium()
        }
        .padding(.top)
        .scrollIndicators(.hidden)
        .padding(.bottom, hasRoundedCorners() ? 16: 5)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
    }
}

extension MainPageGMView {
    
    func platesSort(sort: Bool?) -> some View {

        ForEach(0..<(apiData.fetchData?.appDataValue.count ?? 1), id: \.self){ index in
            if let item = apiData.fetchData?.appDataValue[index] {
                if sort == nil {
                    platesView(item: item, index: index)
                        .padding(.horizontal)
                } else if sort == true {
                    if freeAccess.contains(item.appCategoryTitleEnValue){
                        platesView(item: item, index: index)
                            .padding(.horizontal)
                    }
                } else {
                    if !freeAccess.contains(item.appCategoryTitleEnValue){
                        platesView(item: item, index: index)
                            .padding(.horizontal)
                    }
                }
            }
        }
    }
    
    func platesView(item: AppData, index: Int) -> some View {
        HStack{

            Image(uiImage: UIImage(named: item.appCategoryTitleEnValue == "Hardcore" ? "Wild":
                                    item.appCategoryTitleEnValue == "Wow!" ? "Sexy":
                                    item.appCategoryTitleEnValue == "Netflix" ? "Food Party":
                                    item.appCategoryTitleEnValue == "Globetrotter" ? "Mega Party":
                                    item.appCategoryTitleEnValue) ?? UIImage(named: "MyPack")!)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: 59.58, height: 56.62)
            .padding(.vertical, 19.66)
            .padding(.leading, 24.36)
            .padding(.trailing, 23.78)
            VStack(alignment: .leading){
                Text(String(describing: item.appCategoryTitleValue))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(Color.white)
                    .font(.custom("inter", size: 19.57))
                    .fontWeight(.heavy)
                
                Text(String(describing: item.appTotalCardsValue < 100 ? item.appTotalCardsValue*10: item.appTotalCardsValue) + "cards".localizedPlural(item.appTotalCardsValue, lang: language))
                    .font(.custom("inter", size: 14.87))
                    .fontWeight(.medium)
                    .foregroundStyle(Color.white.opacity(0.37))
                
                if item.appCategoryTitleEnValue == "Dirty" {
                    Text("MOST POPULAR")
                        .font(.custom("inter", size: 11.76))
                        .fontWeight(.heavy)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .foregroundStyle(Color.white)
                        .font(.custom("inter", size: 12.96))
                        .fontWeight(.heavy)
                        .background(Color.white.opacity(0.09))
                        .clipShape(
                            RoundedRectangle(cornerRadius: 19.31)
                        )
                        .padding(.top, -5)
                        .padding(.bottom, 6)
                }
            }
            Spacer()
            Button(action:{
                withAnimation(.easeInOut(duration: 0.2)) {
                    if purchaseManager.hasPremium || freeAccess.contains(item.appCategoryTitleEnValue){
                        selectedInfo = index
                        if !gameInfo.selectedIndex.contains(where: { $0 == index }) {
                            gameInfo.selectedIndex.append(index)
                            gameInfo.addData(item.appCategoryCardsValue, name: item.appCategoryTitleValue, nameEn: item.appCategoryTitleEnValue)
                        }
                    } else {
                        Task {
                            do {
                                try await purchaseManager.loadProducts(paywall: .premium)
                                purchaseManager.isPurchasedShow = true
                            } catch {
                                print(error.localizedDescription)
                            }
                        }
                    }
                }
            }){
                Circle()
                    .frame(width: 28.37)
                    .foregroundStyle(Color.white.opacity(0.12))
                    .overlay {
                        Text("i")
                            .foregroundStyle(Color.white.opacity(0.36))
                            .font(.system(size: 16.62, weight: .heavy))
                    }
            }
            
            Image(systemName: gameInfo.selectedIndex.contains(where: { $0 == index }) ? "checkmark.circle.fill" : "circle.fill")
                .font(.system(size: 28.37))
                .foregroundStyle( !gameInfo.selectedIndex.contains(where: { $0 == index }) ?
                                  Color.white.opacity(0.12) :
                                    Color.white,
                                  LinearGradient(colors: [
                                    Color.init(red: 23/255, green: 168/255, blue: 143/255),
                                    Color.init(red: 11/255, green: 140/255, blue: 117/255)], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: 95.93, alignment: .leading)
        .background(
            LinearGradient(colors: [
                Color.init(red: 27/255, green: 28/255, blue: 55/255),
                Color.init(red: 43/255, green: 45/255, blue: 93/255)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 27)
        )
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)){
                if purchaseManager.hasPremium || freeAccess.contains(item.appCategoryTitleEnValue){
                    if gameInfo.selectedIndex.contains(where: { $0 == index }) {
                        gameInfo.selectedIndex.removeAll(where: { $0 == index })
                        gameInfo.removeData(item.appCategoryCardsValue, name: item.appCategoryTitleValue, nameEn: item.appCategoryTitleEnValue)
                    } else {
                        gameInfo.selectedIndex.append(index)
                        gameInfo.addData(item.appCategoryCardsValue, name: item.appCategoryTitleValue, nameEn: item.appCategoryTitleEnValue)
                    }
                } else {
                    Task {
                        do {
                            try await purchaseManager.loadProducts(paywall: .premium)
                            purchaseManager.isPurchasedShow = true
                        } catch {
                            print(error.localizedDescription)
                        }
                    }
                }
            }
        }
    }
    
    func aiPlatesView(index: Int) -> some View {
        let indexOffset = 20000
        let index = Int(index) + indexOffset
        return ZStack{
            Image("tabler_trash-filled")
                .frame(width: 100, height: 95.93)
                .background(Color.red)
                .cornerRadius(27)
                .padding(.trailing)
                .padding(.leading, -15)
                .offset(x: hasRoundedCorners() ? screen.width/2.65: screen.width/2.75)
                .onTapGesture {
                    do {
                        let cardsArray = try JSONSerialization.jsonObject(with: cardsData[index-indexOffset].cardsArray ?? Data("[]".utf8))

                        if gameInfo.selectedIndex.contains(index) {
                            gameInfo.selectedIndex.removeAll(where: { $0 == index })
                            gameInfo.removeAIData(cardsArray as! [String], name: cardsData[index-indexOffset].collectionName ?? "", nameEn: cardsData[index-indexOffset].collectionName ?? "")
                        }

                    } catch {
                        print(error.localizedDescription)
                    }
                    if cardsData[index-indexOffset].isNewItem {
                        withAnimation {
                            newItemCount -= 1
                        }
                    }
                    viewContext.delete(cardsData[index-indexOffset])
                    deleteDone = true
                    do {
                        try viewContext.save()
                    } catch {
                        print(error.localizedDescription)
                    }
                    isDelete = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                        deleteDone = false
                    }
                }
            HStack {

                Image(uiImage: UIImage(named: "MyPack")!)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 59.58, height: 56.62)
                    .padding(.vertical, 19.66)
                    .padding(.leading, 24.36)
                    .padding(.trailing, 23.78)
                VStack(alignment: .leading){
                    Text(String(describing: cardsData[index-indexOffset].collectionName ?? ""))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(Color.white)
                        .font(.custom("inter", size: 19.57))
                        .fontWeight(.heavy)
                    
                    Text(String(describing: cardsData[index-indexOffset].cardsCount) + "cards".localizedPlural(Int(cardsData[index-indexOffset].cardsCount), lang: language))
                        .font(.custom("inter", size: 14.87))
                        .fontWeight(.medium)
                        .foregroundStyle(Color.white.opacity(0.37))
                    
                    Text("AI PACK")
                        .font(.custom("inter", size: 11.76))
                        .fontWeight(.heavy)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .foregroundStyle(Color.white)
                        .font(.custom("inter", size: 12.96))
                        .fontWeight(.heavy)
                        .background(Color.white.opacity(0.09))
                        .clipShape(
                            RoundedRectangle(cornerRadius: 19.31)
                        )
                        .padding(.top, -5)
                        .padding(.bottom, 6)
                }
                Spacer()
                Button(action:{
                    withAnimation(.easeInOut(duration: 0.2)) {
                        if purchaseManager.hasPremium {
                            do{
                                let cardsArray = try JSONSerialization.jsonObject(with: cardsData[index-indexOffset].cardsArray ?? Data("[]".utf8))
                                selectedInfo = index
                                
                                if cardsData[index-indexOffset].isNewItem {
                                    viewContext.perform {
                                        print(1)
                                        cardsData[index-indexOffset].isNewItem = false
                                        do{
                                            try viewContext.save()
                                            newItemCount -= 1
                                        }catch{
                                            print("cannot save edited data")
                                        }
                                    }
                                }
                                
                                if !gameInfo.selectedIndex.contains(where: { $0 == index }) {
                                    gameInfo.selectedIndex.append(index)
                                    gameInfo.addAIData(cardsArray as! [String], name: cardsData[index-indexOffset].collectionName ?? "", nameEn: cardsData[index-indexOffset].collectionName ?? "")
                                }
                            } catch {
                                print(error.localizedDescription)
                            }
                        } else {
                            Task {
                                do {
                                    try await purchaseManager.loadProducts(paywall: .premium)
                                    purchaseManager.isPurchasedShow = true
                                } catch {
                                    print(error.localizedDescription)
                                }
                            }
                        }
                    }
                }){
                    Circle()
                        .frame(width: 28.37)
                        .foregroundStyle(Color.white.opacity(0.12))
                        .overlay {
                            Text("i")
                                .foregroundStyle(Color.white.opacity(0.36))
                                .font(.system(size: 16.62, weight: .heavy))
                        }
                }
                
                Image(systemName: gameInfo.selectedIndex.contains(where: { $0 == index }) ? "checkmark.circle.fill" : "circle.fill")
                    .font(.system(size: 28.37))
                    .foregroundStyle( !gameInfo.selectedIndex.contains(where: { $0 == index }) ?
                                      Color.white.opacity(0.12) :
                                        Color.white,
                                      LinearGradient(colors: [
                                        Color.init(red: 23/255, green: 168/255, blue: 143/255),
                                        Color.init(red: 11/255, green: 140/255, blue: 117/255)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .padding(.horizontal)
            }
            .frame(maxWidth: .infinity, maxHeight: 95.93, alignment: .leading)
            .background(
                LinearGradient(colors: [
                    Color.init(red: 27/255, green: 28/255, blue: 55/255),
                    Color.init(red: 43/255, green: 45/255, blue: 93/255)], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .overlay(
                Group {
                    if cardsData[index - indexOffset].isNewItem {
                        RoundedRectangle(cornerRadius: 27)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color(red: 23 / 255, green: 168 / 255, blue: 143 / 255),
                                        Color(red: 11 / 255, green: 140 / 255, blue: 117 / 255)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 8
                            )
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 27))
            .shadow(color: !cardsData[index-indexOffset].isNewItem ? Color.clear:
                        Color(red: 11 / 255, green: 140 / 255, blue: 117 / 255), radius: 5, x: 0, y: 0)
            .padding(.horizontal)
            .simultaneousGesture(
                DragGesture()
                    .onChanged { value in
                        if abs(value.translation.width) > abs(value.translation.height) {
                            if deleteOffset2 > -50 {
                                if value.translation.width < 0 {
                                    isDelete = index
                                    deleteOffset = value.translation.width / 2
                                }
                            } else {
                                withAnimation {
                                    deleteOffset = .zero
                                }
                            }
                        }
                    }
                    .onEnded { value in
                        if abs(value.translation.width) > abs(value.translation.height) {
                            if deleteOffset < -50 {
                                withAnimation {
                                    isDelete = index
                                    deleteOffset = -110
                                    deleteOffset2 = -110
                                    print(index)
                                }
                            } else {
                                withAnimation {
                                    deleteOffset = .zero
                                    deleteOffset2 = .zero
                                    isDelete = nil
                                }
                            }
                        }
                    }
            )
            .offset(x: isDelete == index ? deleteOffset: 0)
            .opacity(isDelete == index ? deleteDone ? 0: 1: 1)
            .onTapGesture {
                if isDelete == index {
                    isDelete = nil
                }
                withAnimation(.easeInOut(duration: 0.2)){
                    if purchaseManager.hasPremium {
                        do {
                            let cardsArray = try JSONSerialization.jsonObject(with: cardsData[index-indexOffset].cardsArray ?? Data("[]".utf8))
                            if gameInfo.selectedIndex.contains(where: { $0 == index }) {
                                gameInfo.selectedIndex.removeAll(where: { $0 == index })
                                gameInfo.removeAIData(cardsArray as! [String], name: cardsData[index-indexOffset].collectionName ?? "", nameEn: cardsData[index-indexOffset].collectionName ?? "")
                            } else {
                                if cardsData[index-indexOffset].isNewItem {
                                    viewContext.perform {
                                        print(1)
                                        cardsData[index-indexOffset].isNewItem = false
                                        do{
                                            try viewContext.save()
                                            newItemCount -= 1
                                        }catch{
                                            print("cannot save edited data")
                                        }
                                    }
                                }
                                
                                gameInfo.selectedIndex.append(index)
                                gameInfo.addAIData(cardsArray as! [String], name: cardsData[index-indexOffset].collectionName ?? "", nameEn: cardsData[index-indexOffset].collectionName ?? "")
                            }
                        } catch {
                            print(error.localizedDescription)
                        }
                    } else {
                        Task {
                            do {
                                try await purchaseManager.loadProducts(paywall: .premium)
                                purchaseManager.isPurchasedShow = true
                            } catch {
                                print(error.localizedDescription)
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    MainPageView()
}
