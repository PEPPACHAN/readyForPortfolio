
import SwiftUI
import CoreData

class ScanViewModel: NSObject, ObservableObject {
    @Published var result: ScanModel?
    @Published var isError: Bool = false
    init(result: ScanModel? = nil) {
        self.result = result
    }
    func responseLanguage() -> String {
        
        switch Locale.current.languageCode {
        case "ru", "en", "fr", "de", "es", "it":
            return Locale.current.languageCode ?? "en"
        default: return "en"
        }
    }
    func scan(image: UIImage, moc: NSManagedObjectContext, isIdea: Bool, bundleData: Data? = nil) async -> ScanModel? {
        if !isIdea {
            guard let url = URL(string: "api") else {
                print("load failed...")

                
                return nil
            }
            
            var multipart = MultipartRequest()
            if let dataImage = image.jpegData(compressionQuality: 0.2) {
                multipart.add(
                    key: "photo",
                    fileName: "image.jpg",
                    fileMimeType: "image/jpeg",
                    fileData: dataImage
                )
            }
            
            multipart.add(key: "language", value: String.lang)
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue(multipart.httpContentTypeHeadeValue, forHTTPHeaderField: "Content-Type")
            request.httpBody = multipart.httpBody
            
            do {
                let (data, _) = try await URLSession.shared.data(for: request)
                print(String(data: data, encoding: .utf8))
                print(try? JSONSerialization.jsonObject(with: data))
                
                let newResponse = try JSONDecoder().decode(ScanModel.self, from: data)
                self.result = newResponse

                
                moc.performAndWait {
                    let newHistory = HistoryDB(context: moc)
                    if let dataImage = image.jpegData(compressionQuality: 0.2) {
                        newHistory.image = dataImage
                    }
                    
                    let newGpt = Gpt(context: moc)
                    newGpt.id = UUID()
                    newGpt.gptDescription = newResponse.chat_gpt.description
                    newGpt.gptPrice = newResponse.chat_gpt.price
                    newGpt.gptTitle = newResponse.chat_gpt.title
                    newGpt.gptDidYouKnow = newResponse.chat_gpt.didYouKnow
                    
                    for item in newResponse.chat_gpt.facts {
                        let newFact = Facts(context: moc)
                        newFact.id = UUID()
                        newFact.fact = item
                        newFact.gpt = newGpt
                        newGpt.addToGptFacts(newFact)
                    }
                    
                    if let label = newResponse.chat_gpt.label {
                        for item in label {
                            let newLabel = GptLabel(context: moc)
                            
                            newLabel.id = UUID()
                            newLabel.label = item
                            newLabel.gpt = newGpt
                            newGpt.addToGptLabel(newLabel)
                        }
                    }
                    
                    newHistory.gpt = newGpt
                    newGpt.history = newHistory
                    
                    let newResult = Results(context: moc)
                    
                    for item in newResponse.item_result {
                        newResult.id = UUID()
                        newResult.resultLink = item.link
                        newResult.resultTitle = item.title
                        newResult.resultSource = item.source
                        newResult.resultThumbnail = item.thumbnail
                        newResult.resultSourceIcon = item.source_icon
                        newResult.history = newHistory
                        newHistory.addToResults(newResult)
                    }
                    
                    do {
                        try moc.save()
                    } catch {
                        print("moc: ", error.localizedDescription)
                    }
                    
                }
                
                return newResponse
            } catch {
                isError = true
                print("session err ", error)
                return nil
            }
        } else {
            if let data = bundleData {
                do {
                    let newResponse = try JSONDecoder().decode(ScanModel.self, from: data)
                    self.result = newResponse
                    print(newResponse.chat_gpt.price)
                    return newResponse
                } catch {
                    print("idea decoding error")
                }
            }
            
            return nil
        }
        
    }
}
struct ScanView: View {
    @Environment(\.managedObjectContext) private var moc
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \HistoryDB.timestamp, ascending: true)],
        animation: .default)
    private var history: FetchedResults<HistoryDB>
    
    @Environment(\.openURL) var openURL
    @State var image: UIImage?
    @State var result: ScanModel?
    @Environment(\.presentationMode) var presentation
    @ObservedObject var viewModel: ScanViewModel
    var historyIndex: Int?
    var isIdea: Bool
    var bundleData: Data?
    init(image: UIImage?, viewModel: ScanViewModel, historyIndex: Int? = nil, isIdea: Bool = false, bundleData: Data? = nil) {
        self._image = State(initialValue: image)
        self.viewModel = viewModel
        self.historyIndex = historyIndex
        self.isIdea = isIdea
        self.bundleData = bundleData
    }
    
    var body: some View {
        ZStack {
            if let image {
                VStack {
                    GeometryReader { geometry in
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                        
                            .position(x: geometry.frame(in: .local).midX, y: geometry.frame(in: .local).midY)
                            .onAppear {
                                if let index = historyIndex {
                                    let history = history[index]
                                    
                                    let label = (history.gpt?.gptLabel as? Set<GptLabel>) ?? []
                                    let facts = (history.gpt?.gptFacts as? Set<Facts>) ?? []
                                    
                                    let gptRes = GptRes(
                                        title: history.gpt?.gptTitle ?? "no title",
                                        label: label.map({ $0.label ?? "no label" }),
                                        price: history.gpt?.gptPrice ?? "no price",
                                        description: history.gpt?.gptDescription ?? "no description",
                                        facts: facts.map({ $0.fact ?? "no fact" }),
                                        didYouKnow: history.gpt?.gptDidYouKnow ?? "no didYouKnow")
                                    
                                    var itemResult: [ItemResult] = []
                                    let res = (history.results as? Set<Results>) ?? []
                                    for item in res {
                                        let result = ItemResult(
                                            title: item.resultTitle ?? "no result",
                                            link: item.resultLink ?? "no link",
                                            source: item.resultSource ?? "no source",
                                            source_icon: item.resultSourceIcon ?? "no icon",
                                            thumbnail: item.resultThumbnail ?? "no thumbnail")
                                        itemResult.append(result)
                                    }
                                    
                                    let model = ScanModel(item_result: itemResult, chat_gpt: gptRes)
                                    result = model
                                    
                                } else {
                                    if result == nil {
                                        Task {
                                            if isIdea {
                                                try await Task.sleep(nanoseconds: 1*7_000_000)
                                            }
                                            self.result = await viewModel.scan(image: image, moc: moc, isIdea: isIdea, bundleData: bundleData)
                                        }
                                    }
                                }
                            }
                        
                    }.ignoresSafeArea()
                        .frame(height: UIScreen.main.bounds.height / 2)
                    Spacer()
                }
                ScrollView(.vertical,showsIndicators: false) {
                    VStack() {
                        
                        Spacer().frame(height: UIScreen.main.bounds.height / 2-40)
                        VStack {
                            
                            if !viewModel.isError {
                                if let resultScan = result {
                                    VStack(spacing: 24) {
                                        VStack(alignment: .leading, spacing: 0) {
                                            Text(resultScan.chat_gpt.title)
                                                .font(.system(size: 20,weight: .semibold))
                                                .frame(maxWidth: .infinity,alignment: .leading)
                                            Text(resultScan.chat_gpt.label?.first ?? "")
                                                .font(.system(size: 14,weight: .regular))
                                                .foregroundStyle(.black.opacity(0.3))
                                                .frame(maxWidth: .infinity,alignment: .leading)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .overlay(alignment: .trailing, content: {
                                            Image(isIdea ? "Heart": history[historyIndex ?? history.count-1].isLike ? "HeartON": "Heart")
                                                .onTapGesture {
                                                    print("tap")
                                                    if !isIdea {
                                                        moc.performAndWait {
                                                            print("tap into moc")
                                                            history[historyIndex ?? history.count-1].isLike.toggle()
                                                            print("tap toggle")
                                                            do {
                                                                try moc.save()
                                                                print("tap save")
                                                            } catch {
                                                                print("moc2: ", error.localizedDescription)
                                                            }
                                                        }
                                                    }
                                                }
                                        })
                                        .padding(.top, 12)
                                        Divider()
                                        HStack(spacing: 12) {
                                            VStack(alignment: .leading, spacing: 9) {
                                                Text("Avg. Price".changeLocale())
                                                    .font(.system(size: 14,weight: .medium))
                                                    .foregroundStyle(.white)
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                
                                                Text(resultScan.chat_gpt.price)
                                                    .minimumScaleFactor(0.6)
                                                    .font(.system(size: 24,weight: .semibold))
                                                    .foregroundStyle(.white)
                                                    .frame(maxWidth: .infinity,alignment: .leading)
                                                    .padding(.trailing, 15)
                                            }.frame(maxWidth: .infinity)
                                                .padding(.leading, 16)
                                                .padding(.vertical, 9)
                                                .frame(height: 80, alignment: .top)
                                                .background(RoundedRectangle(cornerRadius: 18).foregroundStyle(Color.acGreen))
                                                
                                            VStack(alignment: .leading, spacing: 9) {
                                                Text("Rating".changeLocale())
                                                    .font(.system(size: 14,weight: .medium))
                                                    .foregroundStyle(.white)
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                
                                                Text("5.0")
                                                    .font(.system(size: 24,weight: .semibold))
                                                    .foregroundStyle(.white)
                                                    .frame(maxWidth: .infinity,alignment: .leading)
                                            }.frame(maxWidth: .infinity)
                                                .padding(.leading, 16)
                                                .padding(.vertical, 9)
                                                .frame(height: 80, alignment: .top)
                                                .background(RoundedRectangle(cornerRadius: 18).foregroundStyle(Color.acYellow))
                                        }
                                        HStack(alignment: .top,spacing: 9) {
                                            Text(resultScan.chat_gpt.description)
                                            
                                        }
                                        ScrollView(.horizontal,showsIndicators: false) {
                                            HStack(alignment: .top, spacing: 30) {
                                                ForEach(resultScan.item_result, id: \.link) { item in
                                                    if let linkURL = URL(string: item.link) {
                                                        Button {
                                                            openURL(linkURL)
                                                        }label: {
                                                            VStack {
                                                                DownloadedImage(
                                                                    urlString: item.thumbnail ?? "media=")
                                                                
                                                                VStack(alignment: .leading, spacing: 4) {
                                                                    Text(item.source ?? "")
                                                                        .font(.system(size: 13,weight: .regular))
                                                                        .foregroundStyle(.black.opacity(0.25))
                                                                        .lineLimit(1)
                                                                        .multilineTextAlignment(.center)
                                                                    Text(item.title)
                                                                        .font(.system(size: 15,weight: .medium))
                                                                        .foregroundStyle(.black.opacity(1.0))
                                                                        .lineLimit(2)
                                                                        .multilineTextAlignment(.center)
                                                                    
                                                                    
                                                                }.frame(width: 164)
                                                            }
                                                        }
                                                        
                                                    }
                                                }
                                            }
                                        }
                                        
                                        .frame(maxHeight: .infinity)
                                        
                                        VStack(alignment: .leading,spacing: 8) {
                                            Text("Interesting Facts".changeLocale())
                                                .font(.system(size: 25,weight: .medium))
                                                .padding(.bottom, 6)
                                            ForEach(resultScan.chat_gpt.facts,id: \.self) { fact in
                                                HStack(spacing: 20) {
                                                    RoundedRectangle(cornerRadius: 6).foregroundStyle(.blue)
                                                        .frame(width: 5)
                                                    Text(fact)
                                                    Spacer()
                                                }
                                                .padding(.all, 16).background(RoundedRectangle(cornerRadius: 15).foregroundStyle(.white))
                                            }
                                        }.padding(.all, 21)
                                            .background(RoundedRectangle(cornerRadius: 20).foregroundStyle(.lightBlue))
                                        Spacer()
                                        Spacer().frame(height: 50)
                                    }.frame(maxWidth: .infinity)
                                        .frame(maxHeight: .infinity)
                                        .padding(.horizontal, 24)
                                        .background(RoundedRectangle(cornerRadius: 25).foregroundStyle(.white))
                                } else {
                                    
                                    RoundedRectangle(cornerRadius: 20).foregroundStyle(.white).frame(height: UIScreen.main.bounds.height / 2 )
                                        .ignoresSafeArea()
                                        .overlay(content: {
                                            GeometryReader { geometry in
                                                LoaderView()
                                                
                                                    .position(x: geometry.frame(in: .local).midX, y: geometry.frame(in: .local).midY)
                                                
                                            }
                                        })
                                    
                                }
                            } else {
                                
                                RoundedRectangle(cornerRadius: 20).foregroundStyle(.white).frame(height: UIScreen.main.bounds.height / 2 )
                                    .ignoresSafeArea()
                                    .overlay(content: {
                                        GeometryReader { geometry in
                                            VStack(spacing: 0) {
                                                Text("Sorry, something went wrong...")
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundStyle(.lensFG)
                                                    .multilineTextAlignment(.center)
                                                    .padding(.bottom, 25)
                                                
                                                Button {
                                                    viewModel.isError = false
                                                    Task {
                                                        self.result = await viewModel.scan(image: image, moc: moc, isIdea: isIdea)
                                                    }
                                                } label: {
                                                    Text("Try again")
                                                        .font(.system(size: 16, weight: .medium))
                                                        .foregroundStyle(.white)
                                                        .padding(.vertical, 14)
                                                        .frame(width: .screen.width/3.38)
                                                        .background(Color.historyCapsule)
                                                        .clipShape(Capsule())
                                                }

                                            }
                                            
                                                .position(x: geometry.frame(in: .local).midX, y: geometry.frame(in: .local).midY)
                                            
                                        }
                                    })
                                
                            }
                            Spacer()
                        }.frame(maxWidth: .infinity)
                            .background(RoundedRectangle(cornerRadius: 20).foregroundStyle(.white).ignoresSafeArea())
                        
                    }
                }
                .introspect(.scrollView, on: .iOS(.v13, .v14, .v15, .v16, .v17, .v18)) { scrollView in
                    scrollView.bounces = false
                    
                }
            } else {
                CameraPage(selectedImage: $image)
            }
        }.overlay(alignment: .topLeading, content: {
            Button {
                presentation.wrappedValue.dismiss()
            } label: {
                Image(.arrowLeft)
                    .padding(.leading,19)
                    .padding(.top, 10)
            }
        })
        .navigationBarBackButtonHidden()
        .onDisappear {
            result = nil
        }
    }
}

#Preview {
    
}
