






import SwiftUI

struct MainPageView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Folders.folderName, ascending: true)],
        animation: .default)
    private var folders: FetchedResults<Folders>
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Notes.timestamp, ascending: true)],
        animation: .default)
    private var notes: FetchedResults<Notes>
    
    private let screen = UIScreen.main.bounds
    private let mainGradient = LinearGradient(
        stops: [
            Gradient.Stop(color: Color(red: 0.53, green: 0.53, blue: 1), location: 0.00),
            Gradient.Stop(color: Color(red: 0.44, green: 0.44, blue: 0.96), location: 0.25),
            Gradient.Stop(color: Color(red: 0.35, green: 0.35, blue: 0.92), location: 0.50),
            Gradient.Stop(color: Color(red: 0.26, green: 0.26, blue: 0.88), location: 0.75),
            Gradient.Stop(color: Color(red: 0.17, green: 0.17, blue: 0.85), location: 1.00),
        ],
        startPoint: UnitPoint(x: 0, y: 0.5),
        endPoint: UnitPoint(x: 1, y: 0.5)
    )
    
    @AppStorage("language") private var language = ""
    @AppStorage("isFirstAppear") private var isFirstAppear: Bool = true
    
    @State private var searchText: String = ""
    @State private var currentFolder: Folders?
    @State private var isCreateFolder: Bool = false
    @State private var isCreateNote: Bool = false
    @State private var folderName = ""
    
    @FocusState private var folderNameFocus
    
    @State private var isDetailView = false
    @State private var note: Notes?
    @State private var date = ""
    @State private var time = ""
    
    var body: some View {
        NavigationView {
            ZStack {

                VStack(spacing: 0){
                    
                    HStack{
                        Text("AI Note Taker")
                            .font(.system(size: 28))
                            .fontWeight(.bold)
                        Image("magicpen")
                        Spacer()
                    }
                    .frame(height: 66, alignment: .bottom)
                    .padding(.leading, 15)
                    .padding(.bottom, 16)
                    .overlay(alignment: .topTrailing) {
                        NavigationLink {
                            SettingsPageView()
                        } label: {
                            Image("setting-2")
                                .padding(.trailing, 15)
                        }
                    }
                    


                    HStack{
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 16))
                        TextField("Search".changeLocale(lang: language), text: $searchText)
                            .font(.system(size: 14))
                        Image(systemName: "microphone.fill")
                            .font(.system(size: 16))
                    }
                    .foregroundStyle(Color.init(red: 0.5, green: 0.5, blue: 0.52))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 7)
                    .background(Color.init(red: 0.93, green: 0.93, blue: 0.94))
                    .cornerRadius(10)
                    .padding(.horizontal, 15)
                    .padding(.bottom, 30)
                    

                    ScrollView(.horizontal) {
                        HStack(spacing: 5){
                            Text("AllNotes".changeLocale(lang: language))
                                .font(.system(size: 16))
                                .fontWeight(.semibold)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .foregroundStyle(currentFolder == nil ? Color.white: Color.black)
                                .background( currentFolder != nil ? AnyView(Color.white) :
                                                AnyView(mainGradient)
                                )
                                .cornerRadius(10)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 10)
                                        .inset(by: 0.5)
                                        .stroke(mainGradient, lineWidth: 1)
                                }
                                .padding(.leading, 15)
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.3)){
                                        currentFolder = nil
                                        updatePredicate()
                                    }
                                }
                            
                            ForEach(folders, id: \.self) { folder in
                                Text(folder.folderName ?? "Unknown folder")
                                    .font(.system(size: 16))
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .foregroundStyle(currentFolder == folder ? Color.white: Color.black)
                                    .background(currentFolder != folder ? AnyView(Color.white) :
                                                    AnyView(mainGradient)
                                    )
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 10)
                                            .inset(by: 0.5)
                                            .stroke(mainGradient, lineWidth: 1)
                                    }
                                    .onTapGesture{
                                        withAnimation(.easeInOut(duration: 0.3)){
                                            currentFolder = folder
                                            updatePredicate()
                                        }
                                    }
                                    .cornerRadius(10)
                            }
                            
                            Image("CreateFolder")
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        isCreateFolder = true
                                    }
                                }
                        }
                    }
                    .padding(.bottom, 13)
                    


                    GeometryReader { proxy in
                        ScrollView(.vertical) {
                            ForEach(Array(stride(from: 0, to: notes.count, by: 2)), id: \.self) { index in
                                HStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .frame(width: (proxy.size.width-5)/2, height: 100)
                                        .foregroundStyle(Color.white)
                                        .overlay(alignment: .leading) {
                                            VStack(alignment: .leading){
                                                Text(notes[index].noteTitle ?? "No title")
                                                    .font(.system(size: 16, weight: .semibold))
                                                Spacer()
                                                
                                                HStack {
                                                    Text(formatTimestamp(notes[index].timestamp ?? Date()))
                                                    Spacer()
                                                    Text(getTime(notes[index].timestamp ?? Date()))
                                                }
                                                .font(.system(size: 12))
                                                .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
                                                
                                            }
                                            .padding(10)
                                        }
                                        .onTapGesture {
                                            isDetailView = true
                                            note = notes[index]
                                            date = formatTimestamp(notes[index].timestamp ?? Date())
                                            time = getTime(notes[index].timestamp ?? Date())
                                        }
                                    
                                    if index != notes.count-1 {
                                        RoundedRectangle(cornerRadius: 10)
                                            .frame(width: (proxy.size.width-5)/2, height: 100)
                                            .foregroundStyle(Color.white)
                                            .overlay(alignment: .leading) {
                                                VStack(alignment: .leading){
                                                    Text(notes[index+1].noteTitle ?? "No title")
                                                        .font(.system(size: 16, weight: .semibold))
                                                    Spacer()
                                                    
                                                    HStack {
                                                        Text(formatTimestamp(notes[index+1].timestamp ?? Date()))
                                                        Spacer()
                                                        Text(getTime(notes[index+1].timestamp ?? Date()))
                                                    }
                                                    .font(.system(size: 12))
                                                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
                                                    
                                                }
                                                .padding(10)
                                            }
                                            .onTapGesture {
                                                isDetailView = true
                                                note = notes[index+1]
                                                date = formatTimestamp(notes[index+1].timestamp ?? Date())
                                                time = getTime(notes[index+1].timestamp ?? Date())
                                            }
                                    }
                                    
                                    
                                    
                                }
                            }
                        }
                        .padding(.horizontal, 15)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .shadow(color: Color.init(red: 233/255, green: 239/255, blue: 245/255), radius: 12, y: 2)
                    

                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isCreateNote = true
                        }
                    } label: {
                        HStack {
                            Image("add-square")
                            Text("NewNote".changeLocale(lang: language))
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.white)
                        .padding(.vertical, 10)
                        .frame(width: screen.width/1.3)
                        .background(mainGradient)
                        .cornerRadius(10)
                    }
                    
                }
                .onAppear{




                }
                

                if isCreateFolder {
                    ZStack {
                        Rectangle()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .ignoresSafeArea(.all)
                            .foregroundStyle(Color.black.opacity(0.3))
                            .onTapGesture {
                                isCreateFolder = false
                            }
                        createFolderView()
                    }
                }
                

                if isFirstAppear {
                    FeaturesPageView()
                }
                

                if isCreateNote {
                    ZStack {
                        Rectangle()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .foregroundStyle(Color.black.opacity(0.6))
                            .ignoresSafeArea(.all)
                            .onTapGesture {
                                isCreateNote = false
                            }
                        newNoteView()
                    }
                }
            }
        }
    }
}

extension MainPageView{

    func formatTimestamp(_ timestamp: Date) -> String {
        let date = timestamp
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date)
    }
    

    func getTime(_ timestamp: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm"
        return dateFormatter.string(from: timestamp)
    }
    


























    
    func createFolderView() -> some View {
        VStack{
            VStack(alignment: .center, spacing: 0){
                Text("NewFolder".changeLocale(lang: language))
                    .font(.system(size: 16))
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.black)
                    .padding(.top, 15)
                    .padding(.bottom, 14)
                TextField("FolderName".changeLocale(lang: language), text: $folderName)
                    .frame(width: 198, height: 38)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(red: 0.5, green: 0.5, blue: 0.52))
                    .multilineTextAlignment(.center)
                    .background(Color.init(red: 0.93, green: 0.93, blue: 0.94))
                    .cornerRadius(10)
                    .padding(.bottom, 15)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity)
            .background(Color.init(red: 0.98, green: 0.97, blue: 0.98))
            .cornerRadius(10)
            .onTapGesture {
                folderNameFocus = false
            }
            .padding(.horizontal, 15)
            HStack {
                Text("Cancel".changeLocale(lang: language))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color(red: 0.5, green: 0.5, blue: 0.52))
                    .frame(width: 170, height: 44, alignment: .center)
                    .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                    .cornerRadius(10)
                    .onTapGesture {
                        isCreateFolder = false
                        folderName = ""
                    }
                Text("Ok".changeLocale(lang: language))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 170, height: 44, alignment: .center)
                    .background(mainGradient)
                    .cornerRadius(10)
                    .onTapGesture {
                        if folderName != "" {
                            viewContext.performAndWait {
                                let newFolder = Folders(context: viewContext)
                                
                                newFolder.folderName = folderName
                                isCreateFolder = false
                                folderName = ""
                                
                                do {
                                    try viewContext.save()
                                } catch {
                                    print(error.localizedDescription)
                                }
                            }
                        } else {
                            isCreateFolder = false
                        }
                    }
            }
        }
    }
    
    func newNoteView() -> some View {
        VStack(spacing: 5) {
            HStack {
                Text("NewNote".changeLocale(lang: language))
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .onTapGesture {
                        isCreateNote = false
                    }
            }
            .foregroundStyle(Color.black)
            .padding(.bottom, 16)
            
            NavigationLink {
                RecordAudio()
            } label: {
                HStack {
                    Text("RecordAudio".changeLocale(lang: language))
                    Spacer()
                    Image("microphone")
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 15)
                .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                .cornerRadius(10)
                
            }
            
            HStack {
                Text("UploadAudio".changeLocale(lang: language))
                Spacer()
                Image("voice-square")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 15)
            .background(Color(red: 0.93, green: 0.93, blue: 0.94))
            .cornerRadius(10)
            
            HStack {
                Text("ScanText".changeLocale(lang: language))
                Spacer()
                Image("scan")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 15)
            .background(Color(red: 0.93, green: 0.93, blue: 0.94))
            .cornerRadius(10)
            
            HStack {
                Text("LoadText".changeLocale(lang: language))
                Spacer()
                Image("document-download")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 15)
            .background(Color(red: 0.93, green: 0.93, blue: 0.94))
            .cornerRadius(10)
            
        }
        .foregroundStyle(.black)
        .padding(10)
        .background(Color.white)
        .cornerRadius(10)
        .padding(.horizontal, 15)
        
    }
    
    func updatePredicate() {
        notes.nsPredicate = currentFolder == nil ? NSPredicate(format: "folder == nil") : NSPredicate(format: "folder == %@", currentFolder!)
    }
}

#Preview {
    MainPageView()
}
