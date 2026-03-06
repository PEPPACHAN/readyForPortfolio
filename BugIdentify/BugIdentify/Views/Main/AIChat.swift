






import SwiftUI

struct AIChat: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Chat.timestamp, ascending: true)],
        animation: .default)
    private var chat: FetchedResults<Chat>
    
    @Environment(\.presentationMode) private var pres
    @StateObject private var purch = PurchMan()
    @AppStorage("pw") private var pw: Bool = true
    @AppStorage("messageLimit") private var messageLimit: Int = 3
    @State private var text: String = ""
    @State private var imagePicker: Bool = false
    @State private var img: UIImage?
    @State private var deleting: Bool = false
    @State var todayID: UUID?
    @FocusState private var focus
    @State private var newItem: Bool = false
    var body: some View {
        VStack {
            Text("Professor")
                .frame(maxWidth: .infinity)
                .font(.geologica(size: 19.48776, weight: .bold))
                .overlay(alignment: .leading) {
                    Button {
                        pres.wrappedValue.dismiss()
                    } label: {
                        Image("arrowRight")
                            .rotationEffect(Angle(degrees: 180))
                            .frame(width: 39.62268, height: 39.62268)
                    }
                }
                .overlay(alignment: .trailing) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            focus = false
                            deleting.toggle()
                        }
                    } label: {
                        Image("dots")
                    }
                    
                }
                .padding(.bottom, 7.38)
                .padding(.horizontal, 16)
            
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {

                    ForEach(0..<chat.count, id: \.self) { index in
                        let chat = chat[index]
                        let date = chat.timestamp?.formattedChatDate()
                        if index != 0 {
                            if chat.timestamp?.formattedChatDate() == self.chat[index-1].timestamp?.formattedChatDate() {
                                if todayID == nil || todayID == chat.id {
                                    Text(date ?? "")
                                        .font(.geologica(size: 16))
                                        .opacity(0.4)
                                        .padding(.top)
                                        .onAppear {
                                            todayID = chat.id
                                        }
                                }
                            }
                        } else {
                            Text(date ?? "")
                                .font(.geologica(size: 16))
                                .opacity(0.4)
                                .padding(.top)
                        }
                        
                        HStack(alignment: .bottom) {
                            if chat.user == "user" { Spacer() }
                            
                            VStack(alignment: .leading) {
                                if let data = chat.imgData, let imgs = UIImage(data: data) {
                                    Image(uiImage: imgs)
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: .size.width/1.81)
                                }
                                Text(chat.text ?? "")
                                    .font(.geologica(size: 16))
                                    .multilineTextAlignment(.leading)
                                    .padding(.bottom, 5)
                                    .padding(.trailing)
                                    .padding(.bottom, 13)
                                    .padding(.top, chat.imgData == nil ? 13: 0)
                                    .padding(.leading, 19)
                                    .padding(.trailing, 28.38)
                            }
                            .frame(width: .infinity)
                            .overlay(alignment: .bottomTrailing) {
                                Text(chat.timestamp?.formattedTime() ?? "")
                                    .font(.geologica(size: 11.34126))
                                    .opacity(0.4)
                                    .padding(.bottom, 5)
                                    .padding(.trailing, 13)
                            }
                            .background(chat.user == "user" ? Color(red: 0.89, green: 1, blue: 0.79): .white)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            .frame(maxWidth: .size.width/1.81, alignment: chat.user != "user" ? .leading: .trailing)
                            .padding(.top, self.chat.first == chat ? 16: 0)
                            .padding(.bottom, self.chat.last == chat ? 16: 0)
                            
                            if chat.user != "user" { Spacer() }
                        }
                    }
                    
                    Spacer()
                        .frame(maxWidth: .infinity, maxHeight: 1)
                        .id("BOTTOM")
                }
                .onChange(of: newItem) { _ in
                    proxy.scrollTo("BOTTOM", anchor: .bottom)
                }
                .onAppear {
                    proxy.scrollTo("BOTTOM", anchor: .bottom)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .background(Color(red: 0.96, green: 0.96, blue: 0.96))
            .padding(.bottom, 8)
            .onTapGesture {
                focus = false
            }
            
            HStack(spacing: 10) {
                Button {
                    focus = false
                    imagePicker = true
                } label: {
                    Image("pickMedia")
                }
                
                TextField("Message", text: $text)
                    .font(.geologica(size: 16))
                    .frame(maxWidth: .infinity)
                    .frame(height: 34)
                    .padding(.leading, 13)
                    .background(Color(red: 0.96, green: 0.96, blue: 0.96))
                    .clipShape(Capsule())
                    .focused($focus)
                
                Button {
                    if text != "" {
                        if !purch.hasPro {
                            sendMess(message: text, image: img?.jpegData(compressionQuality: 0.1))
                            text = ""
                            img = nil
                            
                        } else {
                            if messageLimit >= 0 {
                                sendMess(message: text, image: img?.jpegData(compressionQuality: 0.1))
                                text = ""
                                img = nil
                                messageLimit -= 1
                            } else {
                                pw = true
                            }
                        }
                    }
                } label: {
                    Image("send")
                }
                
                
            }
            .padding(.horizontal, 16)
            .padding(.bottom)
            .overlay(alignment: .topLeading) {
                if let img = img {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 105)
                        .overlay {
                            Image(systemName: "xmark")
                                .font(.geologica(size: 20))
                                .foregroundStyle(.white)
                                .padding(8)
                                .background(Color(red: 0.09, green: 0.09, blue: 0.09).opacity(0.57))
                                .clipShape(Circle())
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 21))
                        .onTapGesture {
                            self.img = nil
                        }
                        .offset(x: 16, y: -130)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .overlay(alignment: .topTrailing) {
            if deleting {
                Button {
                    deleteAll()
                    deleting = false
                } label: {
                    Text("Delete chat")
                        .font(.geologica(size: 16))
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(Color.white)
                        .clipShape(Capsule())
                }
                .offset(x: -16, y: 30)
            }
        }
        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
        .sheet(isPresented: $imagePicker) {
            ImgPicker(selectedImage: $img)
        }
    }
}

#Preview {
    AIChat()
}

extension AIChat {
    
    func sendMess(message: String, image: Data?) {
        let uuid = UUID()
        
        var messages: [MessageModel] = []
        for item in chat {
            messages.append(MessageModel(id: item.id ?? uuid, text: item.text ?? "", timestamp: Date(), imageData: item.imgData, userMessage: true, isAiWritingProcess: false))
        }
        messages.append(MessageModel(id: uuid, text: message, timestamp: Date(), imageData: image, userMessage: true, isAiWritingProcess: false))
        
        addMessage(text: message, imgData: image)
        
        Task {
            let apiResult = await sendMessageToServer(messages: messages, optionalPrompt: "Ты мой личный помощник")
            if let responseText = apiResult?.candidates.last?.content.parts.last?.text {
                print("api: ", apiResult)
                print(responseText)
                
                addMessage(text: responseText, imgData: nil, user: "model")
                
            }













            
        }
    }
    
    func addMessage(text: String, imgData: Data?, user: String = "user") {
        
        viewContext.performAndWait {
            let newItem = Chat(context: viewContext)
            
            newItem.id = UUID()
            newItem.imgData = imgData
            newItem.user = user
            newItem.timestamp = Date()
            newItem.text = text
            newItem.isSuccess = true
            print(1)
            do {
                try viewContext.save()
                print(2)
            } catch {
                print("cannot save message: \(error.localizedDescription)")
            }
        }
        
        newItem.toggle()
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
        
    }
    
}
