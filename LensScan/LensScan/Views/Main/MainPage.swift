






import SwiftUI

struct MainPage: View {
    
    @EnvironmentObject private var tabs: TabSettings
    @StateObject private var purchase = PurchaseManager.shared
    
    @State private var isBurger = false
    @State private var isBurgerSlide = false
    @State private var isTrialShowen = false
    @State private var trial: Trialable?
    
    private let category = [
        "AI Chat Bot", "FoodScan", "PlantScan", "DeviceScan", "PetScan", "CarScan", "CoinScan", "InsectScan", "AntiqueScan", "JewerlyScan", "ClothesScan", "BirdScan"
    ]
    private let categoryColors: [Color] = [
        .categoryBlue, .categoryYellow, .categoryGreen, .categoryBlue, .categoryRed, .categoryGreen, .categoryYellow, .categoryBlue, .categoryRed, .categoryYellow, .categoryGreen, .categoryBlue
    ]
    private let ideasLeft = ["idea plant", "idea parrot", "idea phone", "idea food"]
    private let ideasRight = ["idea house", "idea car", "idea person", "idea sunflower"]
    private let ideasLeftHeight: [CGFloat] = [5.91, 4.01, 3.36, 5.91]
    private let ideasRightHeight: [CGFloat] = [3.36, 4.01, 3.36, 5.91]
    var body: some View {
        NavigationView {
            ZStack {

                Group {
                    VStack(spacing: 0) {
                        

                        HStack(spacing: 0) {
                            Image("icon")
                                .resizable()
                                .frame(width: 46, height: 46)
                                .cornerRadius(11)
                                .shadow(color: Color(red: 0.61, green: 0.61, blue: 0.61).opacity(0.25), radius: 3.68, x: 0, y: 0)
                                .padding(.trailing, 9)
                            Text("LensScan")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.lensFG)
                            
                            Spacer()
                            
                            Image("Settings")
                                .onTapGesture {
                                    withAnimation(.spring(duration: 0.1)) {
                                        isBurger = true
                                    }
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now()+0.1) {
                                        withAnimation(.spring(duration: 0.2)) {
                                            isBurgerSlide = true
                                        }
                                    }
                                }
                        }
                        .padding(.bottom, 18)
                        .padding(.top, 50)
                        
                        

                        if !purchase.hasPremium {
                            HStack(spacing: 0) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Get Premium".changeLocale())
                                        .font(.system(size: 20, weight: .semibold))
                                    Text("unlimited access to unique features".changeLocale())
                                        .font(.system(size: 13))
                                }
                                .frame(width: .screen.width/3)
                                .foregroundStyle(.BG)
                                
                                Spacer()
                                
                                HStack(spacing: 10) {
                                    Image("Crown Star")
                                    Text("Try for Free".changeLocale())
                                        .font(.system(size: 15, weight: .semibold))
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 18)
                                .background(Color.BG)
                                .clipShape(Capsule())
                            }
                            .padding(14)
                            .background(Color.accentColor)
                            .cornerRadius(18)
                            .shadow(color: Color(red: 0.79, green: 0.79, blue: 0.79).opacity(0.25), radius: 4.5, x: 2, y: 4)
                            .shadow(color: Color(red: 0.79, green: 0.79, blue: 0.79).opacity(0.25), radius: 4.5, x: -4, y: -2)
                            .padding(.bottom, 20)
                            .onTapGesture {
                                tabs.state = .paywall
                            }
                            
                        }
                        
                        ScrollView(showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 0) {

                                HStack(spacing: 0) {
                                    NavigationLink {
                                        ScanView(image: nil, viewModel: ScanViewModel(result: nil))
                                            .navigationBarBackButtonHidden()
                                            .navigationBarTitle("")
                                            .navigationBarHidden(true)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 0) {
                                            Text("Scan and find".changeLocale())
                                                .font(.system(size: 20, weight: .semibold))
                                                .multilineTextAlignment(.leading)
                                                .padding(.bottom, 9)
                                                .frame(width: .screen.width/3, alignment: .leading)
                                            
                                            Text("Just point the camera at an object".changeLocale())
                                                .font(.system(size: 13))
                                                .frame(width: .screen.width/3, alignment: .leading)
                                                .multilineTextAlignment(.leading)
                                                .padding(.bottom, 8)
                                            
                                            HStack(spacing: 10) {
                                                Image("Scanner")
                                                Text("Start scan".changeLocale())
                                                    .font(.system(size: 15, weight: .semibold))
                                                    .lineLimit(2)
                                                    .minimumScaleFactor(0.7)
                                                    .foregroundStyle(.BG)
                                            }
                                            .padding(.horizontal, 18)
                                            .padding(.vertical, 14)
                                            .background(Color.acGreen)
                                            .clipShape(Capsule())
                                        }
                                        .overlay(alignment: .topTrailing) {
                                            Image("ellipse-cut")
                                                .offset(x: 10, y: -10)
                                        }
                                    }
                                    Spacer()
                                    
                                    Image("paywall-banner-flower")
                                }
                                .padding(.leading, 14)
                                .background(Color.BG)
                                .cornerRadius(18)
                                .padding(.bottom, 20)
                                

                                NavigationLink {
                                    History()
                                } label: {
                                    HStack(alignment: .top) {
                                        VStack(alignment: .leading, spacing: 8) {
                                            HStack(spacing: 8) {
                                                Image("History 3")
                                                Text("History".changeLocale())
                                                    .font(.system(size: 20, weight: .semibold))
                                                    .foregroundStyle(.accent)
                                            }
                                            
                                            Text("All your scans are stored here".changeLocale())
                                                .font(.system(size: 13))
                                        }
                                        
                                        Spacer()
                                        
                                        Image("Round Arrow Right Up")
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(Color.BG)
                                    .cornerRadius(18)
                                }
                                

                                VStack(alignment: .leading, spacing: 8) {
                                    ForEach(Array(stride(from: 0, to: category.count, by: 2)), id: \.self) { index in
                                        HStack(spacing: 8) {

                                            if category[index] == "AI Chat Bot" {
                                                NavigationLink {
                                                    Chat()
                                                } label: {
                                                    Image(category[index])
                                                        .resizable()
                                                        .frame(width: .screen.width/2.24, height: .screen.height/5.79)
                                                        .offset(x: -10, y: 12)
                                                        .overlay(alignment: .topLeading) {
                                                            HStack(spacing: 4) {
                                                                if category[index] == "AI Chat Bot" {
                                                                    Image("magicpen")
                                                                }
                                                                Text(category[index].changeLocale())
                                                                    .font(.system(size: 16, weight: .semibold))
                                                                    .multilineTextAlignment(.leading)
                                                            }
                                                            .padding(14.5)
                                                        }
                                                        .overlay(alignment: .bottomTrailing) {
                                                            Text("Start".changeLocale())
                                                                .font(.system(size: 14, weight: .semibold))
                                                                .foregroundStyle(.BG)
                                                                .padding(.vertical, 8)
                                                                .padding(.horizontal, 17)
                                                                .background(Color.accent)
                                                                .clipShape(Capsule())
                                                                .padding(12)
                                                        }
                                                        .background(categoryColors[index])
                                                        .cornerRadius(18)
                                                }

                                            } else {
                                                NavigationLink {
                                                    ScanView(image: nil, viewModel: ScanViewModel(result: nil))
                                                        .navigationBarBackButtonHidden()
                                                        .navigationBarTitle("")
                                                        .navigationBarHidden(true)
                                                } label: {
                                                    Image(category[index])
                                                        .resizable()
                                                        .frame(width: .screen.width/2.24, height: .screen.height/5.79)
                                                        .overlay(alignment: .topLeading) {
                                                            HStack(spacing: 4) {
                                                                Text(category[index].changeLocale())
                                                                    .font(.system(size: 16, weight: .semibold))
                                                                    .multilineTextAlignment(.leading)
                                                            }
                                                            .padding(14.5)
                                                        }
                                                        .overlay(alignment: .bottomTrailing) {
                                                            Text("Start".changeLocale())
                                                                .font(.system(size: 14, weight: .semibold))
                                                                .foregroundStyle(.BG)
                                                                .padding(.vertical, 8)
                                                                .padding(.horizontal, 17)
                                                                .background(Color.accent)
                                                                .clipShape(Capsule())
                                                                .padding(12)
                                                        }
                                                        .background(categoryColors[index])
                                                        .cornerRadius(18)
                                                }
                                            }
                                            

                                            if index+1 < category.count {
                                                NavigationLink {
                                                    ScanView(image: nil, viewModel: ScanViewModel(result: nil))
                                                        .navigationBarBackButtonHidden()
                                                        .navigationBarTitle("")
                                                        .navigationBarHidden(true)
                                                } label: {
                                                    Image(category[index+1])
                                                        .resizable()
                                                        .frame(width: .screen.width/2.24, height: .screen.height/5.79)
                                                        .overlay(alignment: .topLeading) {
                                                            HStack(spacing: 4) {
                                                                if category[index+1] == "AI Chat Bot" {
                                                                    Image("magicpen")
                                                                }
                                                                Text(category[index+1].changeLocale())
                                                                    .font(.system(size: 16, weight: .semibold))
                                                                    .multilineTextAlignment(.leading)
                                                            }
                                                            .padding(14.5)
                                                        }
                                                        .overlay(alignment: .bottomTrailing) {
                                                            Text("Start".changeLocale())
                                                                .font(.system(size: 14, weight: .semibold))
                                                                .foregroundStyle(.BG)
                                                                .padding(.vertical, 8)
                                                                .padding(.horizontal, 17)
                                                                .background(Color.accent)
                                                                .clipShape(Capsule())
                                                                .padding(12)
                                                        }
                                                        .background(categoryColors[index+1])
                                                        .cornerRadius(18)
                                                }
                                                
                                            }
                                            
                                        }
                                        .frame(height: .screen.height/5.79)
                                    }
                                }
                                .padding(.vertical, 20)
                                
                                Text("Inspiration Ideas".changeLocale())
                                    .font(.system(size: 18, weight: .semibold))
                                    .padding(.bottom, 12)
                                

                                HStack(alignment: .top, spacing: 8) {
                                    VStack(spacing: 8) {
                                        ForEach(0..<ideasLeft.count, id: \.self) { index in
                                            NavigationLink {
                                                let uiImage = UIImage(named: ideasLeft[index])
                                                let data = findJSON(name: ideasLeft[index])
                                                ScanView(image: uiImage, viewModel: ScanViewModel(result: nil), isIdea: true, bundleData: data)
                                                    .navigationBarBackButtonHidden()
                                                    .navigationBarTitle("")
                                                    .navigationBarHidden(true)
                                            } label: {
                                                Image(ideasLeft[index])
                                                    .resizable()
                                                    .frame(width: .screen.width/2.24, height: .screen.height/ideasLeftHeight[index])
                                                
                                            }
                                            
                                        }
                                    }
                                    
                                    VStack(spacing: 8) {
                                        ForEach(0..<ideasRight.count, id: \.self) { index in
                                            NavigationLink {
                                                let uiImage = UIImage(named: ideasRight[index])
                                                let data = findJSON(name: ideasRight[index])
                                                ScanView(image: uiImage, viewModel: ScanViewModel(result: nil), isIdea: true, bundleData: data)
                                                    .navigationBarBackButtonHidden()
                                                    .navigationBarTitle("")
                                                    .navigationBarHidden(true)
                                            } label: {
                                                Image(ideasRight[index])
                                                    .resizable()
                                                    .frame(width: .screen.width/2.24, height: .screen.height/ideasRightHeight[index])
                                                
                                            }
                                        }
                                    }
                                    
                                }
                                .padding(.bottom, 42)
                                
                            }
                        }
                        .shadow(color: Color(red: 0.79, green: 0.79, blue: 0.79).opacity(0.25), radius: 4.5, x: 2, y: 4)
                        .shadow(color: Color(red: 0.79, green: 0.79, blue: 0.79).opacity(0.25), radius: 4.5, x: -4, y: -2)
                    }
                    
                }
                .overlay(alignment: .bottom) {
                    NavigationLink {
                        ScanView(image: nil, viewModel: ScanViewModel(result: nil))
                            .navigationBarBackButtonHidden()
                            .navigationBarTitle("")
                            .navigationBarHidden(true)
                    } label: {
                        Image("Camera button")
                    }
                    .offset(y: -30)
                }
                .frame(width: .screen.width-36, height: .screen.height)
                .blur(radius: isBurger ? 2: 0)
                
                if isBurger {
                    Rectangle()
                        .foregroundStyle(.clear)
                        .background(.lensFG.opacity(0.16))
                        .frame(width: .screen.width, height: .screen.height)
                        .onTapGesture {
                            withAnimation(.spring(duration: 0.2)) {
                                isBurgerSlide = false
                            }
                            
                            DispatchQueue.main.asyncAfter(deadline: .now()+0.2) {
                                withAnimation(.spring(duration: 0.1)) {
                                    isBurger = false
                                }
                            }
                        }
                    
                    Burger(isBurger: $isBurger, isBurgerSlide: $isBurgerSlide)
                        .background(Color.BG)
                        .roundedCorner(18, corners: [.topLeft, .bottomLeft])
                        .frame(width: .screen.width/1.31, height: .screen.height)
                        .offset(x: isBurgerSlide ? 0: .screen.width/1.31)
                        .frame(width: .screen.width, height: .screen.height, alignment: .trailing)
                        .ignoresSafeArea()
                    
                }
                
            }
        }
        .onAppear {
            Task {
                let arr = ideasLeft + ideasRight
                for name in arr {
                    await scan(name: name)
                }
            }
        }
        .frame(width: .screen.width, height: .screen.height)
        .foregroundStyle(.lensFG)
        .background(Color.BG)
    }
}

#Preview {
    ContentView()
        .environmentObject(TabSettings())
}

extension MainPage {
    func scan(name: String) async -> ScanModel? {
        guard let url = URL(string: "api") else {
            print("load failed...")
            
            return nil
        }
        
        var multipart = MultipartRequest()
        if let image = UIImage(named: name), let dataImage = image.jpegData(compressionQuality: 0.2) {
            multipart.add(
                key: "photo",
                fileName: "image.jpg",
                fileMimeType: "image/jpeg",
                fileData: dataImage
            )
        }
        multipart.add(key: "lang", value: "ru")
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(multipart.httpContentTypeHeadeValue, forHTTPHeaderField: "Content-Type")
        request.httpBody = multipart.httpBody
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            
            let documentDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let fileName = "\(name) \("ru").json"
            print(fileName)
            
            let filePath = documentDir.appendingPathComponent(fileName)
            do {
                let json = try JSONDecoder().decode(ScanModel.self, from: data)
                try data.write(to: filePath)
            } catch {
                print("cannot write file")
            }
            return nil
        } catch {
            print("session err ", error)
            return nil
        }
    }
    
    func findJSON(name: String) -> Data? {
        let fileName = "\(name) \(String.lang)"
        if let fileUrl = Bundle.main.url(forResource: fileName, withExtension: "json") {
            do {
                let data = try Data(contentsOf: fileUrl)
                print(fileName)
                return data
            } catch {
                print("cant find json")
                return nil
            }
        }
        return nil
    }
}
