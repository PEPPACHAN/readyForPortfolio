
import SwiftUIIntrospect
import SwiftUI

struct TutorialView: View {
    @State var selectedTrial: Trialable?
    @State var trialInfoShown: Bool = false
    @State var animation: Bool = true
    @State private var contentOffset: CGPoint = .zero
    var columns: [GridItem] = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        
    ]
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical) {
                HStack {
                    VStack(spacing: 9) {
                        HStack {
                            VStack(spacing: 13) {
                                Spacer()
                                ForEach(TutorialModelGrid1.allCases, id: \.rawValue) { model in
                                    Image(uiImage: model.image)
                                        .onTapGesture {
                                            if model.hasTrial {
                                                withAnimation {
                                                    self.selectedTrial = model
                                                }
                                            }
                                        }
                                        .overlay(content: {
                                            RoundedRectangle(cornerRadius: 26).stroke(.blue,lineWidth: 5)
                                                .opacity(selectedTrial?.rawValue == model.rawValue ? 1.0 : 0.0)
                                        })
                                    
                                }
                                
                                
                            }
                            Spacer()
                            VStack(spacing: 13) {
                                Spacer()
                                ForEach(TutorialModelGrid2.allCases, id: \.rawValue) { model in
                                    Image(uiImage: model.image)
                                        .onTapGesture {
                                            if model.hasTrial {
                                                withAnimation {
                                                    self.selectedTrial = model
                                                }
                                            }
                                        }
                                        .overlay(content: {
                                            RoundedRectangle(cornerRadius: 26).stroke(.blue,lineWidth: 5)
                                                .opacity(selectedTrial?.rawValue == model.rawValue ? 1.0 : 0.0)
                                        })
                                    
                                }
                                
                                
                            }
                            Spacer()
                            VStack {
                                Spacer()
                                ForEach(TutorialModelGrid3.allCases, id: \.rawValue) { model in
                                    Image(uiImage: model.image)
                                        .onTapGesture {
                                            if model.hasTrial {
                                                withAnimation {
                                                    self.selectedTrial = model
                                                }
                                            }
                                        }
                                        .overlay(content: {
                                            RoundedRectangle(cornerRadius: 26).stroke(.blue,lineWidth: 5)
                                                .opacity(selectedTrial?.rawValue == model.rawValue ? 1.0 : 0.0)
                                        })
                                    
                                }
                                
                            }
                            
                        }.padding(.horizontal, 8)
                        VStack {
                            Rectangle().frame(height: 355)
                                .foregroundStyle(.white)
                                .overlay(content: {
                                    VStack(spacing: 12) {
                                        Spacer()
                                        Text("Select a category to explore!".changeLocale())
                                            .font(.system(size: 28,weight: .semibold))
                                            .padding(.horizontal, 15)
                                        Text("Capture detailed insights with just the lens of your phone - whether it's your furry friends, delicious meals, or precious treasures! Just snap a photo and unlock a whole new world of discovery.".changeLocale())
                                            .font(.system(size: 16,weight: .regular))
                                            .multilineTextAlignment(.center)
                                            .padding(.horizontal, 40)
                                        Spacer()
                                        Button {
                                            
                                            trialInfoShown = true
                                        } label: {
                                            Text("Continue".changeLocale())
                                                .font(.system(size: 17,weight: .semibold))
                                                .foregroundStyle(.white)
                                                .padding(.vertical, 23)
                                                .frame(maxWidth: .infinity)
                                                .background(Capsule().fill(.blue))
                                                .padding(.horizontal, 34)
                                        }.disabled(selectedTrial == nil ? true : false)
                                            .opacity(selectedTrial == nil ? 0.5 : 1.0)
                                        Spacer()
                                    }
                                })
                        }
                    }
                    
                }.id(1)
                    .onAppear {
                        DispatchQueue.main.async {
                            withAnimation(.easeInOut(duration: 0)) {
                                proxy.scrollTo(1,anchor: .bottom)
                            }
                        }
                        
                    }
            }
            .introspect(.scrollView, on: .iOS(.v13, .v14, .v15, .v16, .v17, .v18)) { scrollView in
                scrollView.setValue(1.5, forKeyPath: "contentOffsetAnimationDuration")
                scrollView.isScrollEnabled = false
            }
        }
        .foregroundStyle(.lensFG)
        .ignoresSafeArea()
        .fullScreenCover(isPresented: $trialInfoShown, content: {
            if let selectedTrial {
                TrialScanView(selectedTrial: selectedTrial, selected: $trialInfoShown)
            }
        })
        
        
        
    }
    
}

#Preview {
    TutorialView()
}
