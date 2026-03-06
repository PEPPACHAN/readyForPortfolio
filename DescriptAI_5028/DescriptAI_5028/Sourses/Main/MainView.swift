






import SwiftUI

struct MainView: View {
    @StateObject private var vm = MainViewModel()
    @EnvironmentObject private var pageManager: PageManager
    @State private var showChooseSource = false
    @State private var showActionSelection = false
    @State private var selectedFile: File?
    
    var body: some View {
        ZStack(alignment: .bottom) {

            switch vm.selectedTab {
            case .home:
                HomeView()
                    .transition(.move(edge: .leading))
            case .settings:
                SettingsView()
                    .transition(.move(edge: .trailing))
            }
            
        }
        .overlay(alignment: .bottom, content: {
            BottomNavigationBar(selectedTab: $vm.selectedTab, showChooseSource: $showChooseSource)
        })
        .animation(.spring(duration: 0.2), value: vm.selectedTab)
        .sheet(isPresented: $showChooseSource) {
            ChooseSourceView(showActionSelection: $showActionSelection, selectedFile: $selectedFile)
        }
        .sheet(isPresented: $showActionSelection) {
            ActionSelectionView(file: selectedFile)
                .presentationDetents([.height(226)])
        }
    }
}


struct BottomNavigationBar: View {
    @Binding var selectedTab: MainViewModel.MainTab
    @Binding var showChooseSource: Bool
    
    var body: some View {
        HStack {

            Button {
                selectedTab = .home
            } label: {
                VStack(spacing: 4) {
                    Image(.home)
                        .font(.system(size: 22))
                    Text("Home")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.black)
                .opacity(selectedTab == .home ? 1 : 0.6)
            }
            .frame(maxWidth: .infinity)
            

            Button {
                showChooseSource = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 64, height: 64)
                    .background(Color.accentColor)
                    .clipShape(Circle())
                    .shadow(color: Color.accentColor.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .offset(y: -25)
            

            Button {
                selectedTab = .settings
            } label: {
                VStack(spacing: 4) {
                    Image(.setting)
                        .font(.system(size: 22))
                    Text("Settings")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.black)
                .opacity(selectedTab == .settings ? 1 : 0.6)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .background(
            Image(.bottomNav)
                .shadow(color: .black.opacity(0.06), radius: 14, x: 0, y: -1)
                .offset(y: 15)
        )
        .offset(y: 10)
    }
}

#Preview {
    MainView()
}
