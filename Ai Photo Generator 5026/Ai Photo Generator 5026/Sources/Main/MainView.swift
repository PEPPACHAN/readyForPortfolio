






import SwiftUI

struct MainView: View {
    
    @EnvironmentObject private var pages: PagesManager
    @StateObject private var vm: MainViewModel = MainViewModel()
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                VStack(spacing: 0) {
                    HStack {
                        Text(vm.selectedTab == .effects ? "AppName!": "History")
                            .font(.inTight(size: 26, weight: .semibold))
                            .foregroundStyle(.white)
                        
                        Spacer()
                        
                        Image(.settings)
                            .onTapGesture {
                                pages.currentPage = .settings
                            }
                        
                    }
                    .padding(.horizontal)
                    
                    switch vm.selectedTab {
                    case .effects:
                        EffectsView(vm: vm)
                            .transition(.move(edge: .leading))
                    case .history:
                        HistoryView(vm: vm)
                            .transition(.move(edge: .trailing))
                    }
                    
                }
                
                BottomBar
                    .position(x: geo.frame(in: .local).midX, y: geo.frame(in: .local).maxY)
                
            }
            .onAppear {
                vm.loadEffects()
                vm.loadHistory()
            }
            .overlay(alignment: .top) {
                if let err = vm.errorMessage {
                    ZStack {
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        
                        Text(err)
                            .font(.inTight(size: 16, weight: .semibold))
                            .foregroundStyle(.black)
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(Color.purple)
                            .clipShape(RoundedRectangle(cornerRadius: 22))
                            .frame(maxHeight: .infinity, alignment: .top)
                        
                    }
                    .onTapGesture {
                        vm.errorMessage = nil
                        
                    }
                    
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(edges: .bottom)
            .animation(.spring(duration: 0.2), value: vm.selectedTab)
            .animation(.spring(duration: 0.2), value: vm.errorMessage)
        }
    }
    
    var BottomBar: some View {
            Rectangle()
                .frame(maxWidth: .infinity)
                .frame(height: 107)
                .foregroundStyle(.mainBB)
                .clipShape(.rect(cornerRadii: RectangleCornerRadii(topLeading: 40, topTrailing: 40)))
                .overlay(alignment: .top) {
                    HStack(alignment: .bottom) {
                        Button {
                            vm.selectedTab = .effects
                        } label: {
                            VStack {
                                Image(.effects)
                                
                                Text("Effects")
                                    .font(.inTight(size: 15, weight: .medium))
                                    .foregroundStyle(.white)
                            }
                            .opacity(vm.selectedTab == .effects ? 1: 0.7)
                            
                        }
                        
                        Spacer()
                        
                        Button {

                        } label: {
                            VStack {
                                Image(.aiPhoto)
                                
                                Text("Ai photo")
                                    .font(.inTight(size: 15, weight: .medium))
                                    .foregroundStyle(.white)
                                    .opacity(0.7)
                            }
                            
                        }
                        
                        Spacer()
                        
                        Button {
                            vm.selectedTab = .history
                        } label: {
                            VStack {
                                Image(.history)
                                
                                Text("History")
                                    .font(.inTight(size: 15, weight: .medium))
                                    .foregroundStyle(.white)
                            }
                            .opacity(vm.selectedTab == .history ? 1: 0.7)
                            
                        }
                        

                    }
                    .padding(.horizontal, 40)
                    .offset(y: -25)
                    
                }
            
            
    }
    
}


#Preview {
    MainView()
}
