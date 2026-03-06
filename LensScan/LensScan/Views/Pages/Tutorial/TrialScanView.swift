






import SwiftUI

struct TrialScanView: View {
    @EnvironmentObject private var tabs: TabSettings
    let selectedTrial: Trialable
    @State var isLoading = true
    @Binding var selected: Bool
    func loadInfoFromJson() -> String {
        if let path = Bundle.main.path(forResource: selectedTrial.rawValue, ofType: "json") {
            do {
                
                let data = try Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
                let decoder = JSONDecoder()
                let result = try decoder.decode(TrialScanResultModel.self, from: data)
                
                self.resultScan = result
            } catch {
                print(error)
                return "err"

            }
        } else {
            return "nopath"
        }
        return "no"
    }
    @State var resultScan: TrialScanResultModel?
    @State var test = "tes1 1 1  1 1 1 1t"
    func getParameterColor(_ parameter: String) -> Color {
        switch parameter {
        case "$200","$12 313","Lepidoptera","324 m":
            return .accent
        case "6-12 kg","iMac 27'","$7-12","Hybrid tea":
            return .acGreen
        case "$142 355","$1 754","502","New Guinea","France":
            return .acRed
        default:
            return .acYellow
        }
    }
    var body: some View {
        ZStack {
            if isLoading {
                Image(uiImage: selectedTrial.loadingImage)
                    .resizable()
                    .ignoresSafeArea()
                
                    .onAppear {
                        self.test = loadInfoFromJson()
                        Task {
                            
                            try await Task.sleep(nanoseconds: 1 * 700_000_000)
                            withAnimation {
                                isLoading = false
                            }
                        }
                    }
                VStack {
                    Spacer()
                    ProgressView()
                        .tint(.white)
                        .padding(.vertical, 23)
                    
                        .frame(maxWidth: .infinity)
                        .background(Capsule().foregroundStyle(.blue))
                        .padding(.horizontal, 34)
                }
            } else {
                VStack {
                    Image(uiImage: selectedTrial.resultImage)
                        .resizable()
                        .frame(maxWidth: .infinity)
                        .aspectRatio(contentMode: .fit)
                        .ignoresSafeArea()
                    
                    Spacer()
                }
                ScrollView(.vertical,showsIndicators: false) {
                    VStack() {
                        
                        Spacer().frame(height: 300)
                        if let resultScan {
                            VStack(spacing: 24) {
                                VStack(alignment: .leading, spacing: 0) {
                                    Text(resultScan.title.getLocalizableDescription())
                                        .font(.system(size: 20,weight: .semibold))
                                        .frame(maxWidth: .infinity,alignment: .leading)
                                    Text(resultScan.objectType.getLocalizableDescription())
                                        .font(.system(size: 14,weight: .regular))
                                        .foregroundStyle(.black.opacity(0.3))
                                        .frame(maxWidth: .infinity,alignment: .leading)
                                }
                                .frame(maxWidth: .infinity)
                                .overlay(alignment: .trailing, content: {Image(.heart)})
                                .padding(.top, 12)
                                Divider()
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 9) {
                                        Text(resultScan.firstparameterType.getLocalizableDescription())
                                            .font(.system(size: 14,weight: .medium))
                                            .foregroundStyle(.white)
                                            .frame(maxWidth: .infinity,alignment: .leading)
                                        
                                        Text(resultScan.firstparameterValue)
                                            .font(.system(size: 24,weight: .semibold))
                                            .foregroundStyle(.white)
                                            .frame(maxWidth: .infinity,alignment: .leading)
                                    }.frame(maxWidth: .infinity)
                                        .padding(.leading, 16)
                                        .padding(.vertical, 9)
                                        .background(RoundedRectangle(cornerRadius: 18).foregroundStyle(getParameterColor(resultScan.firstparameterValue)))
                                    VStack(alignment: .leading, spacing: 9) {
                                        Text(resultScan.parameterType.getLocalizableDescription())
                                        
                                            .font(.system(size: 14,weight: .medium))
                                            .foregroundStyle(.white)
                                            .frame(maxWidth: .infinity,alignment: .leading)
                                        
                                        Text(resultScan.parameterValue)
                                            .font(.system(size: 24,weight: .semibold))
                                            .foregroundStyle(.white)
                                            .frame(maxWidth: .infinity,alignment: .leading)
                                    }.frame(maxWidth: .infinity)
                                        .padding(.leading, 16)
                                        .padding(.vertical, 9)
                                        .background(RoundedRectangle(cornerRadius: 18).foregroundStyle(getParameterColor(resultScan.parameterValue)))
                                }
                                HStack(alignment: .top,spacing: 9) {
                                    Text(resultScan.description.getLocalizableDescription())
                                    VStack {
                                        Image(uiImage: selectedTrial.image)
                                        HStack {
                                            Text("More Photo")
                                                .font(.system(size: 14,weight: .semibold))
                                            
                                            Image(.rightArrow)
                                        }
                                    }
                                }
                                HStack(spacing: 24) {
                                    ForEach(resultScan.links, id: \.imageURL) { link in
                                        if let img = UIImage(named: link.imageURL) {
                                            VStack(alignment: .leading,spacing: 4) {
                                                Image(uiImage: img).cornerRadius(20)
                                                    .padding(.bottom, 4)
                                                Text(link.websiteURL)
                                                    .font(.system(size: 13,weight: .regular))
                                                    .foregroundStyle(.black.opacity(0.5))
                                                Text(link.websiteTitle)
                                                    .font(.system(size: 15,weight: .medium))
                                                    .foregroundStyle(.black)
                                            }
                                        }
                                        
                                    }
                                }
                                VStack(alignment: .leading,spacing: 8) {
                                    Text("Interesting Facts")
                                        .font(.system(size: 25,weight: .medium))
                                        .padding(.bottom, 6)
                                    ForEach(resultScan.interestingFacts,id: \.en) { fact in
                                        HStack(spacing: 20) {
                                            RoundedRectangle(cornerRadius: 6).foregroundStyle(.blue)
                                                .frame(width: 5)
                                            Text(fact.getLocalizableDescription())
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
                        }
                        
                    }
                }      .introspect(.scrollView, on: .iOS(.v13, .v14, .v15, .v16, .v17, .v18)) { scrollView in
                    scrollView.bounces = false
                }
            }
        }.overlay(alignment: .bottom, content: {
            if isLoading == false {
                Button {
                    tabs.state = .home
                } label: {
                    Text("Continue")
                        .font(.system(size: 17,weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.vertical, 23)
                        .frame(maxWidth: .infinity)
                        .background(Capsule().fill(.blue))
                        .padding(.horizontal, 34)
                }
            }
        })
        .foregroundStyle(.lensFG)
        .onAppear {
            
            
        }
    }
}




