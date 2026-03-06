






import SwiftUI
import SafariServices
import StoreKit

struct PaywallView: View {
    @AppStorage("isOnboard") private var isOnboard: Bool = true
    @StateObject private var vm = PaywallViewModel()
    @StateObject private var purchaseManager = PurchaseManager()
    @EnvironmentObject private var pageManager: PageManager
    @State private var url: URL?
    @State private var isSheet = false
    @State private var isProcessingPurchase = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {

            Image(.pw)
                .resizable()
                .frame(height: 428)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top)
            
            VStack(spacing: 0) {

                VStack(alignment: .leading, spacing: 0) {

                    Button {
                        pageManager.selectedPage = .main
                        isOnboard = false
                    } label: {
                        Image(.x)
                            .foregroundColor(.white)
                    }
                    .padding(.top, 16)
                    
                    Spacer()
                    

                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(vm.benefits, id: \.self) { benefit in
                            HStack(spacing: 12) {
                                Image(.check)
                                    .resizable()
                                    .frame(width: 20, height: 20)
                                Text(benefit)
                                    .foregroundStyle(.white)
                                    .font(.system(size: 18, weight: .medium))
                            }
                            .padding(.horizontal, 45)
                        }
                    }
                    .padding(.bottom, 16)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                

                VStack(spacing: 0) {

                    VStack(spacing: 16) {
                        if purchaseManager.products.isEmpty {

                            ForEach(vm.subscriptions) { subscription in
                                SubscriptionRowView(subscription: subscription) {
                                    vm.selectSubscription(subscription)
                                }
                            }
                        } else {

                            ForEach(Array(purchaseManager.products.enumerated()), id: \.offset) { index, product in
                                SubscriptionRowView(
                                    subscription: vm.getSubscriptionOption(for: product, at: index),
                                    isApphudProduct: true
                                ) {
                                    purchaseManager.chosenProduct = product
                                    vm.selectSubscriptionByIndex(index)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    

                    Text("Cancel Anytime")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .padding(.top, 16)
                    

                    Button {
                        handlePurchase()
                    } label: {
                        if isProcessingPurchase {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.accentColor)
                                .cornerRadius(24)
                        } else {
                            Text("Continue")
                                .font(.helvNeu(size: 18))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(Color.accentColor)
                                .cornerRadius(24)
                        }
                    }
                    .disabled(isProcessingPurchase || purchaseManager.chosenProduct == nil)
                    .opacity((isProcessingPurchase || purchaseManager.chosenProduct == nil) ? 0.6 : 1.0)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    

                    HStack(spacing: 8) {
                        Button("Terms of Use") {
                            url = URL(string: "https://example.com/terms")
                            isSheet = true
                        }
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        
                        Text("•")
                            .foregroundColor(.gray)
                            .font(.system(size: 12))
                        
                        Button("Privacy Policy") {
                            url = URL(string: "https://example.com/privacy")
                            isSheet = true
                        }
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        
                        Text("•")
                            .foregroundColor(.gray)
                            .font(.system(size: 12))
                        
                        Button("Restore") {
                            handleRestore()
                        }
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    }
                    .padding(.top, 20)
                }
                .background(
                    Color.white
                        .clipShape(
                            .rect(
                                cornerRadii: RectangleCornerRadii(
                                    topLeading: 40,
                                    bottomLeading: 0,
                                    bottomTrailing: 0,
                                    topTrailing: 40
                                )
                            )
                        )
                        .ignoresSafeArea()
                )
            }
        }
        .background(Color.black)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $isSheet) {
            WebView(url: url)
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .onAppear {

            Task {
                purchaseManager.initializePaywallConfiguration()

                if let firstProduct = purchaseManager.products.first {
                    purchaseManager.chosenProduct = firstProduct
                }
            }
        }
    }
    
    private func handlePurchase() {
        guard purchaseManager.chosenProduct != nil else {
            return
        }
        
        isProcessingPurchase = true
        
        Task {
            await purchaseManager.processPurchase { success in
                DispatchQueue.main.async {
                    self.isProcessingPurchase = false
                    if success {

                        self.pageManager.selectedPage = .main
                        self.isOnboard = false
                    } else {

                        self.errorMessage = "Purchase failed. Please try again."
                        self.showError = true
                    }
                }
            }
        }
    }
    
    private func handleRestore() {
        isProcessingPurchase = true
        
        purchaseManager.recoverPurchases { success in
            DispatchQueue.main.async {
                self.isProcessingPurchase = false
                if success {

                    self.pageManager.selectedPage = .main
                    self.isOnboard = false
                } else {

                    self.errorMessage = "No purchases found to restore."
                    self.showError = true
                }
            }
        }
    }
}

struct SubscriptionRowView: View {
    let subscription: SubscriptionOption
    var isApphudProduct: Bool = false
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {

                ZStack {
                    Circle()
                        .stroke(subscription.isSelected ? Color.accentColor : Color.gray.opacity(0.3), lineWidth: 1.5)
                        .frame(width: 20, height: 20)
                    
                    if subscription.isSelected {
                        Circle()
                            .fill(Color.accentColor)
                            .frame(width: 12, height: 12)
                    }
                }
                
                HStack(alignment: .bottom, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(subscription.title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        
                        if let _ = subscription.weeklyPrice {
                            Text(subscription.price)
                                .font(.system(size: 15))
                                .foregroundColor(.black)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        if let weeklyPrice = subscription.weeklyPrice {
                            Text(weeklyPrice)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                        } else {
                            Text(subscription.price)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.black)
                            
                        }
                        
                    }
                }
            }
            .frame(height: 40)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(subscription.isSelected ? Color.accentColor : Color(.inactiveBorder), lineWidth: subscription.isSelected ? 2 : 1.25)
            )
            .overlay(alignment: .topTrailing) {
                
                if let discountTag = subscription.discountTag {
                    Text(discountTag)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(subscription.isSelected ? .white: .gray)
                        .frame(width: 100, alignment: .leading)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 5)
                        .background(subscription.isSelected ? Color.accentColor: Color.inactiveBorder)
                        .clipShape(.rect(cornerRadii: RectangleCornerRadii(bottomLeading: 24)))
                        .offset(x: 40)
                }
                
            }
            .mask(RoundedRectangle(cornerRadius: 24))
        }
    }
}

struct WebView: UIViewControllerRepresentable {
    
    let url: URL?
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        if let url = url {
            return SFSafariViewController(url: url)
        }
        return SFSafariViewController(url: URL(string: "")!)
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}


#Preview {
    PaywallView()
        .environmentObject(PageManager())
}
