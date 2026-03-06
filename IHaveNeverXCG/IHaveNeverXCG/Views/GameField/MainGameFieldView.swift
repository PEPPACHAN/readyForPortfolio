






import SwiftUI

struct MainGameFieldView: View {
    @Environment(\.requestReview) var requestReview
    @Binding var selectedTab: Bool
    @Binding var isLoading: Bool

    @State private var currentPage: Int = 0
    @State private var currentPage2: Int = 0
    @State private var currentOffsetX: CGFloat = 0
    @StateObject private var gameInfo = GameInfo.shared
    @StateObject private var apiService = APIService.shared
    @State private var titleOffsetY: CGFloat = 0
    @State private var isExitButtonPressed: Bool = false
    @State private var isDone: Bool = false
    @AppStorage("language") private var language = ""
    @AppStorage("countGames") private var isFirstGame = true
    @State private var showRating: Bool = false
    @State private var isExit: Bool = false
    @State private var textOffsetY: CGFloat = 0
    
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        ZStack{
            VStack(spacing: 10) {
                VStack{
                    HStack{
                        Image(systemName: "chevron.left")
                            .font(.system(size: 27))
                            .foregroundStyle(Color.white)
                            .offset(y: isDone ? hasRoundedCorners() ? -235: -190: 0)
                            .onTapGesture {
                                isExitButtonPressed.toggle()
                                isExit = true
                            }
                        
                        Spacer()
                        
                        VStack{
                            if isDone {
                                if !gameInfo.gameData.isEmpty {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 92.97))
                                        .foregroundStyle(
                                            LinearGradient(colors: [
                                                Color.init(red: 42/255, green: 15/255, blue: 118/255),
                                                Color.init(red: 78/255, green: 28/255, blue: 220/255)
                                            ], startPoint: .top, endPoint: .bottom),
                                            Color.white
                                        )
                                        .padding(.bottom, 12.52)
                                }
                                Text(gameInfo.categoryName[currentPage])
                                    .font(.custom("inter", size: 24.74))
                                    .fontWeight(.heavy)
                                    .foregroundStyle(Color.white)
                                Text(String(describing: gameInfo.cardsCount.values.reduce(0, +)) + "cards".localizedPlural(gameInfo.gameData.count, lang: language))
                                    .font(.custom("inter", size: 15.53))
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color.white.opacity(0.37))
                            } else {
                                Text(gameInfo.categoryName[gameInfo.indexArray[currentPage]])
                                    .font(.custom("inter", size: 24.74))
                                    .fontWeight(.heavy)
                                    .foregroundStyle(Color.white)
                                Text(String(describing: gameInfo.cardsCount.values.reduce(0, +)) + "cards".localizedPlural(gameInfo.gameData.count, lang: language))
                                    .font(.custom("inter", size: 15.53))
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color.white.opacity(0.37))
                            }
                        }
                        .offset(x: -13.5, y: titleOffsetY)
                        
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                    .padding(27.79)
                    
                    HStack{
                        Text("IHN".changeLocale(lang: language))
                            .font(.custom("inter", size: 34.46))
                            .fontWeight(.bold)
                            .foregroundStyle(Color.white)
                        
                        Spacer()
                        
                        Text(String(describing: currentPage2 + 1) + "/" + String(gameInfo.indexArray.count > 50 ? 50:  gameInfo.indexArray.count))
                            .font(.custom("inter", size: 18.33))
                            .fontWeight(.semibold)
                            .padding(.vertical, 9.24)
                            .padding(.horizontal, 20.05)
                            .background(Color.white.opacity(0.13))
                            .clipShape(RoundedRectangle(cornerRadius: 21.54))
                    }
                    .padding(.top)
                    .padding(.bottom, 34.06)
                    .padding(.horizontal, 28)
                    .foregroundStyle(Color.green)
                    .offset(y: isDone ? -297: 0)
                }
                .frame(maxHeight: .infinity)
                .padding(.top, 48.68)
                
                if !isDone {
                    if !gameInfo.gameData.isEmpty{
                        ZStack {
                            ForEach((currentPage..<min(currentPage + 3, (gameInfo.indexArray.count > 50 ? 50:  gameInfo.indexArray.count))).reversed(), id: \.self) { index in
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(index == currentPage
                                          ? Color.white
                                          : index == currentPage + 1
                                          ? Color(red: 243/255, green: 241/255, blue: 248/255, opacity: 1)
                                          : Color(red: 238/255, green: 237/255, blue: 238/255, opacity: 0.75))
                                    .offset(x: index==currentPage ? currentOffsetX: CGFloat(index - currentPage), y: CGFloat(index - currentPage) * -20)
                                    .scaleEffect(1 - CGFloat(index - currentPage) * 0.05)
                                    .animation(.easeInOut, value: currentPage)
                                    .frame(width: screen.width/1.16, height: screen.height/1.9)
                                    .overlay {
                                        VStack(spacing: 71.21) {
                                            Text(!gameInfo.gameData.isEmpty ? gameInfo.gameData[gameInfo.indexArray[index]].capitalizeFirstLetter(): "")
                                                .font(.custom("inter", size: 24.66))
                                                .fontWeight(.bold)
                                                .frame(maxWidth: screen.width/1.52, maxHeight: screen.height/8.11)
                                                .lineLimit(3)
                                                .minimumScaleFactor(0.7)
                                                .padding(.horizontal)
                                                .offset(x: index==currentPage ? currentOffsetX: CGFloat(index - currentPage), y: CGFloat(index - currentPage) * textOffsetY)
                                                .scaleEffect(1 - CGFloat(index - currentPage) * 0.05)
                                                .animation(.easeInOut, value: currentPage)
                                            
                                            Image(uiImage: UIImage(named: gameInfo.categoryNameEn[gameInfo.indexArray[index]] == "Hardcore" ? "Wild":
                                                                    gameInfo.categoryNameEn[gameInfo.indexArray[index]] == "Wow!" ? "Sexy":
                                                                    gameInfo.categoryNameEn[gameInfo.indexArray[index]] == "Netflix" ? "Food Party":
                                                                    gameInfo.categoryNameEn[gameInfo.indexArray[index]] == "Globetrotter" ? "Mega Party":
                                                                    gameInfo.categoryNameEn[gameInfo.indexArray[index]]) ?? UIImage(named: "MyPack")!)
                                                .resizable()
                                                .aspectRatio(contentMode: .fill)
                                                .frame(width: 157.88, height: 186.73)
                                                .offset(x: index==currentPage ? currentOffsetX: CGFloat(index - currentPage), y: CGFloat(index - currentPage) * -20)
                                                .scaleEffect(1 - CGFloat(index - currentPage) * 0.05)
                                                .animation(.easeInOut, value: currentPage)
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal)
                        
                        HStack(spacing: 58) {

                            Button(action: {
                                if currentPage > 0 {
                                    currentPage2 -= 1
                                    withAnimation(.easeInOut(duration: 0.3)){
                                        currentOffsetX = UIScreen.main.bounds.width
                                        currentPage -= 1
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2){
                                        withAnimation(.easeInOut(duration: 0.5)){
                                            currentOffsetX = 0
                                        }
                                    }
                                }
                            }) {
                                Image("chivronLeft")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: hasRoundedCorners() ? 80.83: 65)
                            }
                            .disabled(currentPage2 == 0)
                            
                            Button {
                                onTap()
                            } label: {
                                Image("chivronRight")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: hasRoundedCorners() ? 80.83: 65)
                            }
                        }
                        .padding(.bottom, 50)
                        .padding(.top, hasRoundedCorners() ? 20: 5)
                        
                    }
                } else {

                    VStack(spacing: 25){
                        Button(action: {
                            if isFirstGame {
                                showRating = true
                                isFirstGame = false
                            } else {
                                selectedTab = false
                                gameInfo.isGameStarted = false
                                isLoading = true
                            }
                        }) {
                            Text("exitToMenu".changeLocale(lang: language))
                                .font(.custom("inter", size: 16))
                                .fontWeight(.bold)
                                .padding(12.72)
                        }
                        
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                currentPage = 0
                                currentPage2 = 0
                                titleOffsetY = 0
                                isDone = false
                            }
                        }) {
                            Text("repeat".changeLocale(lang: language))
                                .font(.custom("inter", size: 16))
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 25)
                                .background(Color.init(red: 56/255, green: 25/255, blue: 145/255))
                                .clipShape(RoundedRectangle(cornerRadius: 100))
                                .padding(.horizontal, 29)
                        }
                    }
                    .offset(y: hasRoundedCorners() ? 0: -20)
                    .foregroundStyle(.white)
                }
            }
        }
        .foregroundStyle(.black)
        .onAppear{
            if hasRoundedCorners(){
                textOffsetY = -20
            } else {
                textOffsetY = 0
            }
            gameInfo.selectedIndex = []
        }
        .onDisappear{
            isExitButtonPressed = false
            gameInfo.categoryName = []
            gameInfo.categoryNameEn = []
            gameInfo.gameData = []
            gameInfo.indexArray = []
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(colors: [
                Color.init(red: 42/255, green: 15/255, blue: 118/255),
                Color.init(red: 78/255, green: 28/255, blue: 220/255)
            ], startPoint: .top, endPoint: .bottom))
        .tabViewStyle(.page(indexDisplayMode: .never))
        
        if showRating {
            requestRating()
                .foregroundStyle(.black)
        }
        
        if isExitButtonPressed {
            Rectangle()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundStyle(Color.black.opacity(0.4))
                .ignoresSafeArea(.all)
                .onTapGesture {
                    isExitButtonPressed.toggle()
                }
            askView()
                .frame(width: 300)
                .padding(.horizontal, 22)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 27))
        }
    }
}

extension MainGameFieldView {
    func onTap() {

        if currentPage2+1 == (gameInfo.indexArray.count > 50 ? 50:  gameInfo.indexArray.count) {
            print("==", currentPage2, gameInfo.gameData.count-1)
            withAnimation(.easeInOut(duration: 0.2)){
                isDone = true
                titleOffsetY = 100
            }
            print(isDone)
        }
        if currentPage2+1 != (gameInfo.indexArray.count > 50 ? 50:  gameInfo.indexArray.count) {
            print("!=", currentPage2, gameInfo.gameData.count-1)
            if currentPage2+1 < (gameInfo.indexArray.count > 50 ? 50:  gameInfo.indexArray.count) {
                currentPage2 += 1
                if currentPage2 == 1 || currentPage2 == 9 {
                    requestReview()
                }
                if currentPage2 == 4 {
                    showRating = true
                }
                withAnimation(.easeInOut(duration: 0.3)){
                    currentOffsetX = UIScreen.main.bounds.width
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    currentPage += 1
                    currentOffsetX = 0
                }
            }
        }
    }
    
    func askView() -> some View {

        Group{
            RoundedRectangle(cornerRadius: 23)
                .foregroundStyle(Color.white)
                .padding(.horizontal, 35)
                .frame(height: 198)
            VStack{
                Text("exit".changeLocale(lang: language))
                    .font(.custom("inter", size: 20))
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.black)
                    .multilineTextAlignment(.center)
                HStack{
                    Image(systemName: "xmark")
                        .font(.system(size: 25))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .foregroundColor(Color.white)
                        .background(Color.init(red: 56/255, green: 25/255, blue: 145/255))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .onTapGesture {
                            isExitButtonPressed.toggle()
                        }
                    Spacer()
                    Image(systemName: "checkmark")
                        .font(.system(size: 25))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .foregroundColor(Color.init(red: 209/255, green: 209/255, blue: 209/255))
                        .background(Color.init(red: 241/255, green: 241/255, blue: 241/255))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .onTapGesture {
                            if !isFirstGame{
                                isExitButtonPressed = false
                                gameInfo.isGameStarted = false
                                selectedTab = false
                                isLoading = true
                            } else {
                                isExitButtonPressed = false
                                showRating = true
                                isExit = true
                                isFirstGame = false
                            }
                        }
                }
                .padding(5)
            }
        }
    }
    
    func requestRating() -> some View {

        ZStack{
            Rectangle()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundStyle(Color.black.opacity(0.4))
                .ignoresSafeArea(.all)
                .onTapGesture {
                    showRating = false
                    isExit = false
                }
            RequestReviewView(isNeedExit: $isExit, showRating: $showRating, isRatingPresent: $isExitButtonPressed)
        }
    }
}

#Preview {
    MainPageView()
}
