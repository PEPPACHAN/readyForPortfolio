






import SwiftUI
import CoreData

struct Chat: View {
    @EnvironmentObject private var tabs: TabSettings
    @Environment(\.presentationMode) private var presentationMode
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ChatDB.timestamp, ascending: true)],
        animation: .default)
    private var chat: FetchedResults<ChatDB>
    
    @AppStorage("chatLimit") private var chatLimit = 3
    
    @State private var isDelete = false
    @State private var isDots = false
    @State private var isSheetMove = false
    @State private var isPlus = false
    @State private var isNewItem = false
    @State private var isErrorInfo: UUID?
    @State private var text = ""
    @State private var isImagePicker = false
    @State private var selectedImage: UIImage?
    @StateObject private var camera = CameraModel()
    @StateObject private var purchaseManager = PurchaseManager.shared
    
    @FocusState private var isFocuse: Bool
    
    var body: some View {
        NavigationView {
            ZStack {
                VStack(spacing: 18) {
                    ScrollViewReader { proxy in
                        ScrollView(showsIndicators: false) {
                            VStack {
                                ForEach (0..<chat.count, id: \.self) { index in
                                    let message = chat[index]
                                    HStack(alignment: .bottom) {
                                        if message.isUser { Spacer() }
                                        
                                        VStack(alignment: message.isUser ? .trailing: .leading) {
                                            if let data = message.imageData, let image = UIImage(data: data) {
                                                Image(uiImage: image)
                                                    .resizable()
                                                    .aspectRatio(contentMode: .fit)
                                                    .frame(width: .screen.width/1.45)
                                                    .cornerRadius(12)
                                            }
                                            Text(message.messageText ?? "no text")
                                        }
                                        .padding(12)
                                        .background(message.isUser ? Color.accent: Color.aiChatBox)
                                        .foregroundStyle(message.isUser ? .BG: .lensFG)
                                        .cornerRadius(18)
                                        .frame(maxWidth: .screen.width / 1.45, alignment: message.isUser ? .trailing : .leading)
                                        .id(index)
                                        
                                        if !message.isSuccess {
                                            Image("errorInfoCircle")
                                                .onTapGesture {
                                                    withAnimation(.easeInOut(duration: 0.2)) {
                                                        isErrorInfo = message.id
                                                    }
                                                }
                                        }
                                        
                                        if !message.isUser { Spacer() }
                                        
                                    }
                                    .frame(width: .screen.width-44)
                                    .overlay(alignment: .bottomTrailing) {
                                        if isErrorInfo == message.id {
                                            VStack {
                                                Button {
                                                    let messageText = message.messageText ?? ""
                                                    var img: UIImage?
                                                    
                                                    if let data = message.imageData, let image = UIImage(data: data) {
                                                        img = image
                                                    }
                                                    if messageText != "" {
                                                        sendMessage(message: messageText, image: img)
                                                    }
                                                    
                                                    deleteMessage(message: message)
                                                } label: {
                                                    Text("Resend".changeLocale())
                                                        .padding(.horizontal, 6)
                                                }
                                                
                                                Divider()
                                                
                                                Button {
                                                    deleteMessage(message: message)
                                                } label: {
                                                    Text("Delete".changeLocale())
                                                        .padding(.horizontal, 6)
                                                }
                                                
                                            }
                                            .font(.system(size: 16))
                                            .fixedSize(horizontal: true, vertical: false)
                                            .frame(height: 76)
                                            .foregroundStyle(.black)
                                            .background(Color.BG)
                                            .cornerRadius(18)
                                            .shadow(color: Color(red: 0.79, green: 0.79, blue: 0.79).opacity(0.25), radius: 4.5, x: 2, y: 4)
                                            .shadow(color: Color(red: 0.79, green: 0.79, blue: 0.79).opacity(0.25), radius: 4.5, x: -4, y: -2)
                                        }
                                    }
                                }
                                
                                Color.clear
                                    .frame(height: 1)
                                    .id("BOTTOM")
                            }
                            .onChange(of: isNewItem) { _ in
                                proxy.scrollTo("BOTTOM", anchor: .bottom)
                            }
                            .onAppear {
                                proxy.scrollTo("BOTTOM", anchor: .bottom)
                            }
                            
                        }
                        .padding(.bottom, 80)
                        .onTapGesture {
                            isFocuse = false
                            isErrorInfo = nil
                        }
                        .overlay(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 18)
                                .foregroundStyle(.BG)
                                .frame(width: .screen.width, height: selectedImage != nil || isPlus ? .screen.height/4.94 : .screen.height/9)
                                .shadow(color: Color(red: 0.79, green: 0.79, blue: 0.79).opacity(0.25), radius: 4.5, x: 2, y: 4)
                                .shadow(color: Color(red: 0.79, green: 0.79, blue: 0.79).opacity(0.25), radius: 4.5, x: -4, y: -2)
                                .ignoresSafeArea()
                                .overlay(alignment: .top) {
                                    VStack(spacing: 20) {
                                        if isPlus || selectedImage != nil {
                                            HStack {
                                                if isPlus {
                                                    HStack(spacing: 20) {
                                                        Image("selectPhoto")
                                                            .onTapGesture {
                                                                isImagePicker = true
                                                            }
                                                        NavigationLink {
                                                            CameraPage(selectedImage: $selectedImage, page: .chat)
                                                        } label: {
                                                            Image("openCamera")
                                                        }
                                                        
                                                    }
                                                }
                                                
                                                Spacer()
                                                
                                                if let image = selectedImage {
                                                    Image(uiImage: image)
                                                        .resizable()
                                                        .aspectRatio(contentMode: .fit)
                                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                                        .frame(height: 60)
                                                        .overlay(alignment: .topTrailing) {
                                                            Image(systemName: "xmark")
                                                                .font(.system(size: 16, weight: .semibold))
                                                                .foregroundStyle(.white)
                                                                .shadow(radius: 2, x: 1, y: 1)
                                                                .padding(5)
                                                        }
                                                        .onTapGesture {
                                                            withAnimation(.spring(duration: 0.2)) {
                                                                selectedImage = nil
                                                            }
                                                        }
                                                }
                                            }
                                        }
                                        
                                        HStack(spacing: 0) {
                                            Button {
                                                if !isFocuse {
                                                    withAnimation(.spring(duration: 0.2)) {
                                                        isPlus.toggle()
                                                    }
                                                } else {
                                                    isFocuse = false
                                                }
                                            } label: {
                                                Image(
                                                    !isFocuse ?
                                                    !isPlus ? "plusCircleActive":
                                                        "xmark-circle":
                                                        "plusCircleInactive")
                                                .resizable()
                                                .aspectRatio(contentMode: .fit)
                                                .frame(height: 38)
                                            }
                                            .padding(.trailing, 8)
                                            
                                            RoundedRectangle(cornerRadius: 30)
                                                .frame(height: 38)
                                                .foregroundStyle(.white)
                                                .overlay(content: {
                                                    RoundedRectangle(cornerRadius: 30)
                                                        .stroke(Color.border, lineWidth: 1)
                                                })
                                                .overlay {
                                                    HStack {
                                                        TextField("Message".changeLocale(), text: $text)
                                                            .font(.system(size: 16))
                                                            .focused($isFocuse)
                                                            .padding(.leading, 8)
                                                        
                                                        Button {
                                                            if text != "" {
                                                                if chatLimit > 0 || purchaseManager.hasPremium {
                                                                    sendMessage(message: text.trimmingCharacters(in: .whitespacesAndNewlines), image: selectedImage)
                                                                } else {
                                                                    tabs.state = .paywall
                                                                }
                                                            }
                                                        } label: {
                                                            Image("sendArrow")
                                                                .opacity(text == "" ? 0.5: 1)
                                                        }
                                                        
                                                    }
                                                    .padding(.leading, 18.61)
                                                    .padding(.trailing, 13.39)
                                                }
                                            
                                        }
                                    }
                                    .padding(.top, 20)
                                    .padding(.horizontal, 18)
                                }
                                .offset(y: .screen.height == CGFloat(667) ? 0: 25)
                        }
                    }
                }
                
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image("back")
                    }
                    
                }
                
                ToolbarItem(placement: .principal) {
                    Text("AI Chat".changeLocale())
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isDots = true
                        }
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation(.bouncy(duration: 0.2)) {
                                isSheetMove = true
                            }
                        }
                    } label: {
                        Image("threeDots")
                    }
                    
                }
                
            }
        }
        .onChange(of: camera.photo) { _ in
            selectedImage = camera.photo
        }
        .onChange(of: selectedImage) { _ in
            isPlus = false
        }
        .onChange(of: isFocuse){ _ in
            isPlus = false
        }
        .sheet(isPresented: $isImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .blur(radius: isDots ? 2: 0)
        .overlay(alignment: .bottom, content: {
            if isDots {
                Rectangle()
                    .frame(width: .screen.width, height: .screen.height)
                    .foregroundStyle(.zatemnenieWithBlur)
                    .onTapGesture {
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
                    .offset(y: isSheetMove ? 500: 850)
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
                                .padding(.bottom, 6)
                            
                            Text("This action cannot be undone.".changeLocale())
                                .font(.system(size: 16, weight: .medium))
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
                                withAnimation(.bouncy(duration: 0.2)) {
                                    isSheetMove = false
                                    isDelete = false
                                }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        isDots = false
                                        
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
        .background(Color.BG)
        .navigationBarBackButtonHidden()
        .foregroundStyle(.lensFG)
    }
}

#Preview {
    ContentView()
        .environmentObject(TabSettings())
}


extension Chat {
    
    func sendMessage(message: String, image: UIImage?) {
        var data: Data?
        let uuid = UUID()
        
        if let image = image {
            data = image.jpegData(compressionQuality: 0.2)
        }
        
        var messages: [MessageModel] = []
        for item in chat {
            messages.append(MessageModel(id: item.id ?? uuid, text: item.messageText ?? "", timestamp: Date(), imageData: nil, userMessage: true, isAiWritingProcess: false))
        }
        messages.append(MessageModel(id: uuid, text: message, timestamp: Date(), imageData: data, userMessage: true, isAiWritingProcess: false))
        
        viewContext.performAndWait {
            let newItem = ChatDB(context: viewContext)
            
            newItem.id = uuid
            newItem.imageData = data
            newItem.isUser = true
            newItem.timestamp = Date()
            newItem.messageText = message

            newItem.isSuccess = true
            print(1)
            do {
                try viewContext.save()
                text = ""
                selectedImage = nil
                chatLimit -= 1
                print(2)
            } catch {
                print("cannot save message: \(error.localizedDescription)")
            }
        }
        
        isNewItem.toggle()
        
        Task {
            let apiResult = await sendMessageToServer(messages: messages, optionalPrompt: "Ты мой личный помощник")
            if let responseText = apiResult?.text {
                print("apiResult: ", apiResult)
                print(responseText)
                viewContext.performAndWait {
                    let newItem = ChatDB(context: viewContext)
                    
                    newItem.id = UUID()
                    newItem.imageData = nil
                    newItem.isUser = false
                    newItem.timestamp = Date()
                    newItem.messageText = responseText
                    newItem.isSuccess = true
                    print(1)
                    do {
                        try viewContext.save()
                        text = ""
                        selectedImage = nil
                        print(2)
                    } catch {
                        print("cannot save message: \(error.localizedDescription)")
                    }
                }
            } else {
                let errMessage = chat.last
                
                viewContext.performAndWait {
                    errMessage?.isSuccess = false
                    
                    do {
                        try viewContext.save()
                    } catch {
                        print("cannot toggle isSuccess field")
                    }
                }
            }
            
        }
    }
    
    func deleteMessage(message: ChatDB) {
            viewContext.delete(message)
            
            do {
                try viewContext.save()
                print("Сообщение успешно удалено")
            } catch {
                print("Ошибка при сохранении после удаления: \(error)")
                viewContext.rollback()
            }
    }
    
    func deleteAll() {
        for item in chat {
            viewContext.delete(item)
        }
        
        do {
            try viewContext.save()
            print("Все данные ChatDB успешно удалены")
        } catch {
            print("Ошибка при сохранении после удаления: \(error)")
            viewContext.rollback()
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
    
}









