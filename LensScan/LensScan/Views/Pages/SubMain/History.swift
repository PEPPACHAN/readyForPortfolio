






import SwiftUI

struct History: View {
    @Environment(\.presentationMode) private var presentationMode
    @Environment(\.managedObjectContext) private var moc
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \HistoryDB.timestamp, ascending: false)],
        animation: .default)
    private var history: FetchedResults<HistoryDB>
    
    @State private var selectedTab: Tabs = .scans
    @State private var isDelete = false
    @State private var isDots = false
    @State private var isSheetMove = false
    @State private var selectedImage: UIImage?
    
    @State private var deleteIndex: Int?
    @State private var isDeleting = false
    @State private var deleteOffset: CGFloat = .zero
    @State private var deleteOffset2: CGFloat = .zero
    @State private var deleteDone: Bool = false
    
    var isCamera: Bool
    
    init(isCamera: Bool = false) {
        self.isCamera = isCamera
    }
    
    var body: some View {
        NavigationView {
            VStack {

                ZStack {
                    Capsule()
                        .frame(width: .screen.width-44, height: 45)
                        .foregroundStyle(.aiChatBox)
                    
                    Capsule()
                        .frame(width: (.screen.width-22)/2, height: 45)
                        .frame(maxWidth: .screen.width-22, alignment: selectedTab == .scans ? .leading: .trailing)
                        .foregroundStyle(.historyCapsule)
                    
                    HStack(spacing: 4) {
                        Text("Scans".changeLocale())
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(selectedTab == .scans ? .white: .border)
                            .frame(width: (.screen.width-22)/2, height: 45)
                            .contentShape(Capsule())
                            .onTapGesture {
                                withAnimation(.bouncy(duration: 0.2)) {
                                    selectedTab = .scans
                                    updatePredicate()
                                }
                            }
                        Text("Favorite".changeLocale())
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(selectedTab == .favs ? .white: .border)
                            .frame(width: (.screen.width-22)/2, height: 45)
                            .contentShape(Capsule())
                            .onTapGesture {
                                withAnimation(.bouncy(duration: 0.2)) {
                                    selectedTab = .favs
                                    updatePredicate()
                                }
                            }
                    }
                }

                
                
                if history.isEmpty {

                    VStack(spacing: 0) {
                        Image("Scan")
                            .padding(.bottom, 30)
                        Text("Empty space".changeLocale())
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.lensFG)
                            .padding(.bottom, 12)
                        Text("Your scans will be stored here".changeLocale())
                            .font(.system(size: 15))
                            .foregroundStyle(.historySubText)
                    }
                    .position(x: .screen.midX, y: .screen.midY/1.3)
                } else {

                    List(0..<history.count, id: \.self) { index in

                        Rectangle()
                            .frame(width: .screen.width-36)
                            .foregroundStyle(.categoryRed)
                            .overlay(alignment: .trailing) {
                                Image("trashCan")
                                    .padding(.trailing, 21.5)
                            }
                            .onTapGesture {
                                moc.delete(history[index])
                                do {
                                    try moc.save()
                                    deleteDone = true
                                } catch {
                                    print(error.localizedDescription)
                                }
                                deleteIndex = nil
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                    deleteDone = false
                                }
                            }
                            .overlay {

                                VStack {
                                    HStack(spacing: 13) {
                                        if let data = history[index].image, let image = UIImage(data: data) {
                                            Image(uiImage: image)
                                                .resizable()
                                                .frame(width: 80, height: 80)
                                                .cornerRadius(16)
                                                .padding(.top, 12)
                                        } else {
                                            RoundedRectangle(cornerRadius: 16)
                                                .foregroundStyle(.border.opacity(0.8))
                                                .frame(width: 80, height: 80)
                                                .padding(.top, 12)
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(history[index].gpt?.gptTitle ?? "no title")
                                                .font(.system(size: 16, weight: .medium))
                                            Text("".localizedDateString(from: history[index].timestamp ?? Date()))
                                                .font(.system(size: 13))
                                                .foregroundStyle(.black.opacity(0.7))
                                        }
                                        .multilineTextAlignment(.leading)
                                        
                                        Spacer()
                                        
                                        Image(history[index].isLike ? "HeartON": "Heart")
                                            .onTapGesture {
                                                history[index].isLike.toggle()
                                            }
                                        
                                    }
                                    .padding(.bottom, 20)
                                    
                                }
                                .padding(.horizontal, 12)
                                .background(Color.white)
                                .frame(width: .screen.width-36)
                                .background {
                                    NavigationLink("") {
                                        if let data = history[index].image, let image = UIImage(data: data) {
                                            ScanView(image: image, viewModel: ScanViewModel(result: nil), historyIndex: index)
                                                .navigationBarBackButtonHidden()
                                                .navigationBarTitle("")
                                                .navigationBarHidden(true)
                                        }
                                    }
                                }
                                
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    moc.delete(history[index])
                                    do {
                                        try moc.save()
                                        deleteDone = true
                                    } catch {
                                        print(error.localizedDescription)
                                    }
                                    deleteIndex = nil
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                                        deleteDone = false
                                    }
                                } label: {
                                    Image(.trashCan)
                                    
                                }
                                .tint(.clear)
                            }
                        
                    }.listStyle(.plain).environment(\.defaultMinListRowHeight, 120)
     


                }
                
            }
            .blur(radius: isDots ? 2: 0)
            .overlay(alignment: .bottom, content: {
                if !isCamera {
                    NavigationLink {
                        CameraPage(selectedImage: $selectedImage, page: .camera)
                    } label: {
                        Image("Camera button")
                            .offset(y: .screen.height == CGFloat(667) ? -70: -50)
                    }
                }

            })
            .overlay(alignment: .bottom, content: {
                if isDots {
                    Rectangle()
                        .frame(width: .screen.width, height: .screen.height+100)
                        .foregroundStyle(.zatemnenieWithBlur)
                        .onTapGesture {
                            withAnimation(.bouncy(duration: 0.2)) {
                                isSheetMove = false
                            }
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    isDots = false
                                    isDelete = false
                                }
                            }
                        }
                        .offset(y: 20)
                    
                    RoundedRectangle(cornerRadius: 18)
                        .frame(width: .screen.width, height: 400)
                        .foregroundStyle(.BG)
                        .overlay(alignment: .top) {
                            VStack {
                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        isDelete = true
                                    }
                                    withAnimation(.bouncy(duration: 0.2)) {
                                        isSheetMove = false
                                    }
                                    
                                } label: {
                                    Text("Delete All".changeLocale())
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundStyle(.BG)
                                        .frame(width: .screen.width-110, height: 52)
                                        .background(Color.acRed)
                                        .clipShape(Capsule())
                                }
                                
                                Button {
                                    withAnimation(.bouncy(duration: 0.2)) {
                                        isSheetMove = false
                                    }
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            isDots = false
                                            isDelete = false
                                        }
                                    }
                                } label: {
                                    Text("Cancel".changeLocale())
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundStyle(.accent)
                                        .frame(width: .screen.width-110, height: 52)
                                        .contentShape(Capsule())
                                }
                            }
                            .padding(.vertical, 23.5)
                        }
                        .offset(y: isSheetMove ? .screen.height == CGFloat(667) ? 350: 500: 850)
                }
            })
            .overlay(content: {
                if isDelete {
                    RoundedRectangle(cornerRadius: 18)
                        .foregroundStyle(.white)
                        .frame(width: .screen.width-90, height: 217)
                        .overlay {
                            VStack(spacing: 0) {
                                Text("Are you sure you want to delete?".changeLocale())
                                    .font(.system(size: 20, weight: .semibold))
                                    .frame(width: .screen.width-110)
                                    .minimumScaleFactor(0.7)
                                    .padding(.bottom, 6)
                                
                                Text("This action cannot be undone.".changeLocale())
                                    .font(.system(size: 16, weight: .medium))
                                    .frame(width: .screen.width-110)
                                    .minimumScaleFactor(0.7)
                                    .padding(.bottom, 16)
                                
                                Button {

                                    deleteAll()
                                } label: {
                                    Text("Delete".changeLocale())
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundStyle(.BG)
                                        .frame(width: .screen.width-132, height: 52)
                                        .background(Color.acRed)
                                        .clipShape(Capsule())
                                        .padding(.bottom, 7)
                                    
                                }
                                
                                Button {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            isDots = false
                                            isDelete = false
                                        }
                                    }
                                } label: {
                                    Text("Cancel".changeLocale())
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundStyle(.accent)
                                        .frame(width: .screen.width-66, height: 52)
                                        .contentShape(Rectangle())
                                }
                                
                                
                            }
                            .foregroundStyle(.black)
                        }
                }
                
            })
            .offset(y: 60)
            .overlay(alignment: .top, content: {
                if !isCamera {
                    HStack {
                        Button {
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            Image("Arrow Left")
                        }
                        
                        Spacer()
                        
                        Text("History".changeLocale())
                            .font(.system(size: 20, weight: .semibold))
                        
                        Spacer()
                        
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isDots = true
                            }
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                withAnimation(.bouncy(duration: 0.2)) {
                                    isSheetMove = true
                                }
                            }
                        } label: {
                            Image("threeDots")
                        }
                    }
                    .frame(width: .screen.width-40)
                }
            })
        }
        .background(Color.white)
        .foregroundStyle(.lensFG)
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    MainPage()
}

extension History {
    enum Tabs {
        case scans
        case favs
    }
    
    func deleteAll() {
        for item in history {
            moc.delete(item)
        }
        
        do {
            try moc.save()
            print("Все данные ChatDB успешно удалены")
        } catch {
            print("Ошибка при сохранении после удаления: \(error)")
            moc.rollback()
        }
        
        withAnimation(.bouncy(duration: 0.2)) {
            isSheetMove = false
            isDelete = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeInOut(duration: 0.2)) {
                isDots = false
                
            }
        }
        
    }
    
    func updatePredicate() {
        history.nsPredicate = selectedTab == .scans ? NSPredicate(value: true) : NSPredicate(format: "isLike == %@", NSNumber(value: true))
    }
}
