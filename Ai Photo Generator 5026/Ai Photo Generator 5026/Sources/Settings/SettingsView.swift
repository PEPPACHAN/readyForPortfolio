






import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var pages: PagesManager
    var body: some View {
        Button {
            pages.currentPage = .main
        } label: {
            Text("Back")
        }

    }
}

#Preview {
    SettingsView()
}
