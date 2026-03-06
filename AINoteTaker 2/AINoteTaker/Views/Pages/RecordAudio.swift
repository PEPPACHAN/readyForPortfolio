






import SwiftUI

struct RecordAudio: View {
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Folders.folderName, ascending: true)],
        animation: .default)
    private var folders: FetchedResults<Folders>
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Notes.timestamp, ascending: true)],
        animation: .default)
    private var notes: FetchedResults<Notes>
    
    @Environment(\.presentationMode) private var presentationMode
    private let languagesArr = ["en", "fr", "es", "de", "ru", "it"]
    private let screen = UIScreen.main.bounds
    @State private var choice = ""
    @State private var selectedFolder: Folders?
    @State private var isSelectLanguage = false
    @State private var isSelectFolder = false
    @StateObject private var recorder = AudioRecorder()
    @StateObject private var player = AudioPlayer()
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
    private let stopGradient = LinearGradient(
        stops: [
            Gradient.Stop(color: Color(red: 0.97, green: 0.5, blue: 0.5), location: 0.00),
            Gradient.Stop(color: Color(red: 0.95, green: 0.4, blue: 0.41), location: 0.25),
            Gradient.Stop(color: Color(red: 0.92, green: 0.31, blue: 0.33), location: 0.50),
            Gradient.Stop(color: Color(red: 0.9, green: 0.22, blue: 0.24), location: 0.75),
            Gradient.Stop(color: Color(red: 0.88, green: 0.13, blue: 0.15), location: 1.00),
        ],
        startPoint: UnitPoint(x: 0.03, y: 0.5),
        endPoint: UnitPoint(x: 0.96, y: 0.5)
    )
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Text("Record")
                    .font(.system(size: 24, weight: .semibold))
                
                Text("Recording language")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 10)
                    .padding(.top, 30)
                
                HStack {
                    switch recorder.language {
                    case "en":
                        Text("English")
                    case "fr":
                        Text("French")
                    case "es":
                        Text("Spanish")
                    case "de":
                        Text("German")
                    case "ru":
                        Text("Russian")
                    case "it":
                        Text("Italian")
                    default:
                        Text("English")
                    }
                    
                    Spacer()
                    Image("Open List")
                }
                .font(.system(size: 14))
                .padding(.vertical, 15)
                .padding(.horizontal, 10)
                .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
                .cornerRadius(10)
                .onTapGesture {
                    choice = recorder.language
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isSelectLanguage = true
                    }
                }
                
                Text("Folder")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 10)
                    .padding(.top, 15)
                
                HStack {
                    Text(recorder.folder?.folderName ?? "Folder")
                        .font(.system(size: 14))
                    Spacer()
                    Image("Open List")
                }
                .padding(.vertical, 15)
                .padding(.horizontal, 10)
                .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
                .cornerRadius(10)
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedFolder = recorder.folder
                        isSelectFolder = true
                    }
                }
                
                Spacer()
                

                if recorder.isRecording {
                    VStack(spacing: 5) {
                        Image("record-circle")
                        Text("Recording")
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
                    }
                    .padding(.bottom, 30)
                    
                    RecordButton(action: recorder.stopRecording, label: "Stop", color: stopGradient)
                        .frame(width: screen.width/2.5)
                } else {
                    if !recorder.recordingSegments.isEmpty {
                        Text("Pause")
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
                            .padding(.bottom, 30)
                        HStack(spacing: 5) {
                            ActionButton(title: "Delete", color: stopGradient) {
                                recorder.deleteRecording()
                            }
                            .opacity(0.5)
                            
                            ActionButton(title: "Continue", color: mainGradient) {
                                recorder.continueRecording()
                            }
                            .frame(width: screen.width/2.5)
                            
                            ActionButton(title: "Save", color: mainGradient) {
                                recorder.saveRecording()
                            }
                            .opacity(0.5)
                        }
                    } else {
                        RecordButton(action: recorder.startRecording, label: "Start", color: mainGradient)
                            .padding(.horizontal, 47)
                    }
                }
                
            }
            .padding(.horizontal, 15)
            
            

            if isSelectLanguage {
                Rectangle()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea()
                    .foregroundStyle(Color(red: 0.1, green: 0.11, blue: 0.11).opacity(0.6))
                    .onTapGesture {
                        isSelectLanguage = false
                    }
                    .overlay(alignment: .center) {
                        openLanguage()
                    }
            }
            

            if isSelectFolder {
                Rectangle()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea()
                    .foregroundStyle(Color(red: 0.1, green: 0.11, blue: 0.11).opacity(0.6))
                    .onTapGesture {
                        isSelectFolder = false
                    }
                    .overlay(alignment: .center) {
                        openFolders()
                    }
            }
            
        }
        .foregroundStyle(.black)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                HStack(spacing: 0) {
                    Image("Back Icon")
                    Text("Back")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundStyle(.black)
                .onTapGesture {
                    presentationMode.wrappedValue.dismiss()
                }
            }
        }
        
    }
}

extension RecordAudio {
    func openLanguage() -> some View {
        VStack(spacing: 0) {
            VStack(spacing: 5) {
                HStack {
                    Text("Recording language")
                        .font(.system(size: 16, weight: .semibold))
                    Spacer()
                    Image("close-circle")
                }
                .padding(.bottom, 21)
                .foregroundStyle(.black)
            
                ForEach(languagesArr, id: \.self) { item in
                    switch item {
                    case "en":
                        HStack {
                            Text("English")
                            Spacer()
                            Image(choice == item ? "checkmark": "ring")
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 15)
                        .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                        .cornerRadius(10)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                choice = item
                            }
                        }
                    case "fr":
                        HStack {
                            Text("French")
                            Spacer()
                            Image(choice == item ? "checkmark": "ring")
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 15)
                        .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                        .cornerRadius(10)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                choice = item
                            }
                        }
                    case "es":
                        HStack {
                            Text("Spanish")
                            Spacer()
                            Image(choice == item ? "checkmark": "ring")
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 15)
                        .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                        .cornerRadius(10)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                choice = item
                            }
                        }
                    case "de":
                        HStack {
                            Text("German")
                            Spacer()
                            Image(choice == item ? "checkmark": "ring")
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 15)
                        .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                        .cornerRadius(10)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                choice = item
                            }
                        }
                    case "ru":
                        HStack {
                            Text("Russian")
                            Spacer()
                            Image(choice == item ? "checkmark": "ring")
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 15)
                        .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                        .cornerRadius(10)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                choice = item
                            }
                        }
                    case "it":
                        HStack {
                            Text("Italian")
                            Spacer()
                            Image(choice == item ? "checkmark": "ring")
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 15)
                        .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                        .cornerRadius(10)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                choice = item
                            }
                        }
                    default:
                        HStack {
                            Text("nil")
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 15)
                        .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                        .cornerRadius(10)
                    }
                }
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
            .padding(10)
            .background(Color.white)
            .cornerRadius(10)
            
            HStack(spacing: 5) {
                Text("Cancel")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                    .cornerRadius(10)
                    .onTapGesture {
                        isSelectLanguage = false
                        choice = ""
                    }
                
                Text("Ok")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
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
                    )
                    .cornerRadius(10)
                    .onTapGesture {
                        recorder.language = choice
                        choice = ""
                        isSelectLanguage = false
                    }
                
            }
            .padding(.top, 5)
            
        }
        .padding(.horizontal, 15)

    }
    
    func openFolders() -> some View {
        VStack(spacing: 0) {
            VStack(spacing: 5) {
                HStack {
                    Text("Select folder")
                        .font(.system(size: 16, weight: .semibold))
                    Spacer()
                    Image("close-circle")
                }
                .padding(.bottom, 21)
                .foregroundStyle(.black)
            
                ForEach(folders, id: \.self) { folder in
                    HStack {
                        Text(folder.folderName ?? "Folder")
                        Spacer()
                        Image(selectedFolder == folder ? "checkmark": "ring")
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 15)
                    .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                    .cornerRadius(10)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedFolder = folder
                        }
                    }
                }
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
            .padding(10)
            .background(Color.white)
            .cornerRadius(10)
            
            HStack(spacing: 5) {
                Text("Cancel")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                    .cornerRadius(10)
                    .onTapGesture {
                        isSelectFolder = false
                        selectedFolder = nil
                    }
                
                Text("Ok")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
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
                    )
                    .cornerRadius(10)
                    .onTapGesture {
                        recorder.folder = selectedFolder
                        selectedFolder = nil
                        isSelectFolder = false
                    }
                
            }
            .padding(.top, 5)
            
        }
        .padding(.horizontal, 15)

    }
    
    struct RecordButton: View {
        let action: () -> Void
        let label: String
        let color: LinearGradient
        
        var body: some View {
            Button(action: action) {
                Text(label)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(color)
                    .cornerRadius(10)
                    .padding(.bottom, 40)
            }
        }
    }

    struct ActionButton: View {
        let title: String
        let color: LinearGradient
        let action: () -> Void
        
        var body: some View {
            Button(action: action) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(color)
                    .cornerRadius(10)
                    .padding(.bottom, 40)
            }
        }
    }
}

#Preview {
    RecordAudio()
}
