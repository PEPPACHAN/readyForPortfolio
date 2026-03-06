
import SwiftUI
import SwiftUIIntrospect

struct SearchSheet: View {
    @StateObject private var purch = PurchMan()
    @AppStorage("pw") private var pw: Bool = true
    @AppStorage("scanLimit") private var scanLimit: Int = 2
    @Environment(\.managedObjectContext) private var moc
    @Binding var searched: Bool
    @StateObject private var cam: CameraModel = .shared
    @Binding var searchView: Bool
    @Binding var result: ScanResult?
    @Binding var history: HistoryDB?
    @State private var error: Bool = false
    @State private var isLike: Bool = false
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack {
                Spacer()
                    .frame(height: .size.height/3)
                
                VStack {
                    
                   if let _ = result {
                        Detail(
                            searched: $searched,
                            searchView: $searchView,
                            result: $result
                        )
                    } else {
                        DataLoading(error: $error)
                            .onAppear {
                                Task {
                                    if let img = cam.image {
                                        await scanBug(img: img, moc: moc) { result in
                                            switch result {
                                            case .success(let success):
                                                if purch.hasPro {
                                                    if scanLimit >= 0 {
                                                        scanLimit -= 1
                                                        self.result = success
                                                    } else {
                                                        pw = true
                                                    }
                                                } else {
                                                    self.result = success
                                                }
                                            case .failure(let failure):
                                                error = true
                                                print("Error: \(failure.localizedDescription)")
                                            }
                                        }
                                    }
                                }
                            }
                            .onChange(of: error) { _ in
                                Task {
                                    if !error {
                                        if let img = cam.image {
                                            await scanBug(img: img, moc: moc) { result in
                                                switch result {
                                                case .success(let success):
                                                    if purch.hasPro {
                                                        if scanLimit >= 0 {
                                                            scanLimit -= 1
                                                            self.result = success
                                                        } else {
                                                            pw = true
                                                        }
                                                    } else {
                                                        self.result = success
                                                    }
                                                case .failure(let failure):
                                                    error = true
                                                    print("Error: \(failure.localizedDescription)")
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                    }
                    
                }
                .frame(maxWidth: .infinity)
                .background(Color(red: 0.88, green: 0.96, blue: 0.81).ignoresSafeArea())
                .clipShape(ShapeCorners(radius: 39, corners: [.topLeft, .topRight]))
                .overlay(alignment: .top, content: {
                    RoundedRectangle(cornerRadius: 100)
                        .foregroundStyle(Color(red: 0.59, green: 0.73, blue: 0.45))
                        .frame(width: 36, height: 4)
                        .padding(.top, 10)
                    
                })
                .overlay(alignment: .top) {
                    if let result = result {
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 5.78) {
                                Text(result.name)
                                    .font(.geologica(size: 29.03286, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(2)
                                Text(result.bugClass)
                                    .font(.geologica(size: 16.52277, weight: .light))
                                    .foregroundStyle(.white.opacity(0.62))
                                    .lineLimit(2)
                            }
                            .shadow(radius: 1)
                            
                            Spacer()
                            
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    isLike.toggle()
                                    if let _ = history {
                                        self.history!.isLike.toggle()
                                        do {
                                            try moc.save()
                                        } catch {
                                            print("cant save like")
                                        }
                                    }
                                }
                            } label: {
                                Image("heart \(isLike ? "on": "off")")
                                    .frame(width: 39.62, height: 39.62)
                                    .background(Color(red: 0.09, green: 0.09, blue: 0.09).opacity(0.55))
                                    .clipShape(Circle())
                            }
                            
                        }
                        .frame(height: 120)
                        .padding(.horizontal)
                        .offset(y: -130)
                        
                    }
                }
                .offset(y: 40)
            }
        }
        .introspect(.scrollView, on: .iOS(.v13, .v14, .v15, .v16, .v17, .v18)) { scroll in
            scroll.bounces = false
        }
        .onDisappear {
            result = nil
            cam.image = nil
            history = nil
        }
        .offset(y: 60)
    }
}
