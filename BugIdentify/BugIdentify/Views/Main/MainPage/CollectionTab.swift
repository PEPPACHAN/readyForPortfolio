
import SwiftUI

struct CollectionTab: View {
    @Environment(\.managedObjectContext) private var moc
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \HistoryDB.timestamp, ascending: false)],
        animation: .default)
    private var history: FetchedResults<HistoryDB>
    
    @State private var collectionTab: Tabs = .history
    @State private var collectionsOffset: CGFloat = .zero
    @State private var offsetItem: HistoryDB?
    
    var body: some View {
        VStack(spacing: 0) {

            HStack {
                Text("Collections".translate())
                    .font(.geologica(size: 19.48776, weight: .bold))
                Spacer()
                NavigationLink {
                    Settings()
                        .navigationBarBackButtonHidden()
                } label: {
                    Image("settings")
                }
                
            }
            .padding(.bottom, 25)
            .padding(.horizontal)
            
            RoundedRectangle(cornerRadius: 100)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .foregroundStyle(.white)
                .overlay(alignment: collectionTab == .saved ? .leading : .trailing){
                    RoundedRectangle(cornerRadius: 100)
                        .frame(width: .size.width/2.11, height: 42.35294)
                        .foregroundStyle(Color(red: 0.19, green: 0.84, blue: 0.25))
                        .padding(.horizontal, 3)
                }
                .overlay {
                    GeometryReader { geometry in
                        let geo = geometry.frame(in: .local)
                        HStack {
                            Text("Saved".translate())
                                .font(.geologica(size: 15.02137))
                                .foregroundStyle(collectionTab == .saved ? .white : Color(red: 0.43, green: 0.43, blue: 0.43))
                                .onTapGesture {
                                    collectionTab = .saved
                                    withAnimation(.spring(duration: 0.2)) {
                                        page()
                                        collectionsOffset = .zero
                                    }
                                }
                            Spacer()
                            Text("History".translate())
                                .font(.geologica(size: 15.02137, weight: .semibold))
                                .foregroundStyle(collectionTab == .history ? .white : Color(red: 0.43, green: 0.43, blue: 0.43))
                                .onTapGesture {
                                    collectionTab = .history
                                    withAnimation(.spring(duration: 0.2)) {
                                        page()
                                        collectionsOffset = .zero
                                    }
                                }
                        }
                        .frame(width: geo.width/1.56)
                        .position(x: geo.midX, y: geo.midY)
                    }
                }
                .animation(.bouncy(duration: 0.2), value: collectionTab)
                .padding(.bottom, 21)
                .padding(.horizontal)
            
            List(history) { item in
                RoundedRectangle(cornerRadius: 26)
                    .frame(maxWidth: .infinity)
                    .frame(height: 80)
                    .foregroundStyle(Color(red: 0.98, green: 0.99, blue: 0.97))
                    .overlay {
                        HStack(spacing: 21) {
                            if let data = item.img, let img = UIImage(data: data) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 59, height: 59)
                                    .clipShape(RoundedRectangle(cornerRadius: 18))
                                    .padding(.leading, 10)
                            } else {
                                RoundedRectangle(cornerRadius: 18)
                                    .foregroundStyle(Color(red: 0.94, green: 0.94, blue: 0.94))
                                    .frame(width: 59, height: 59)
                                    .padding(.leading, 10)
                            }
                            VStack(alignment: .leading, spacing: 3.4) {
                                HStack(spacing: 0) {
                                    Text(item.titleBug ?? "No Bug")
                                        .font(.geologica(size: 19.73327))
                                        .fontWeight(.semibold)
                                        .foregroundStyle(Color(red: 0.16, green: 0.82, blue: 0.18))
                                        .multilineTextAlignment(.leading)

                                }
                                Text(item.bugClass ?? "No Description")
                                    .font(.geologica(size: 13.15552))
                                    .fontWeight(.light)
                                    .opacity(0.62)
                                    .multilineTextAlignment(.leading)
                            }
                            
                            Spacer()
                            
                            Image("heart \(item.isLike ? "on": "off his")")
                                .onTapGesture {
                                    withAnimation(.spring(duration: 0.2)) {
                                        item.isLike.toggle()
                                        
                                        do {
                                            try moc.save()
                                        } catch {
                                            print("cant save")
                                        }
                                    }
                                }
                                .padding(.trailing, 21)
                        }
                    }
                    .background(
                        NavigationLink("") {
                            Camera(isGal: false, result: fillModel(history: item), history: item)
                        }
                    )
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            deleteItem(item: item)
                        } label: {
                            Image(.trashBin)
                            
                        }
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)








            }
            .listStyle(.plain)
            .environment(\.defaultMinListRowHeight, 90)
            .frame(maxWidth: .infinity)
            .padding(.horizontal)
            .tint(.clear)
            
        }
    }
}

#Preview {
    MainView()
}

extension CollectionTab {
    
    func deleteItem(item: HistoryDB) {
        moc.delete(item)
        do {
            try moc.save()
        } catch {
            print("cant delete")
            moc.rollback()
        }
    }
    
    enum Tabs {
        case saved
        case history
    }
    
    func page() {
        history.nsPredicate = collectionTab == .history ? NSPredicate(value: true) : NSPredicate(format: "isLike == %@", NSNumber(value: true))
    }
}
