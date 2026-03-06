






import SwiftUI
import CoreData
import AVKit
import AVFoundation
import UIKit

struct TranscriptionView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var pageManager: PageManager
    let file: File
    
    @StateObject private var playerVM = PlayerViewModel()
    @State private var player: AVPlayer?
    @State private var tempFileURL: URL?
    @State private var isEditMode = false
    @State private var selectedTranscripts: Set<Transcript> = []
    @State private var isCopied = false
    @State private var showShareSheet = false
    @State private var showRateUs = false
    @AppStorage("hasShownRateUs") private var hasShownRateUs = false
    @State private var hasCheckedRateUs = false
    @State private var showSummery = false
    
    @FetchRequest private var transcripts: FetchedResults<Transcript>
    
    init(file: File) {
        self.file = file
        _transcripts = FetchRequest(
            entity: Transcript.entity(),
            sortDescriptors: [NSSortDescriptor(keyPath: \Transcript.timecode, ascending: true)],
            predicate: NSPredicate(format: "file == %@", file)
        )
    }
    
    var body: some View {
        VStack(spacing: 0) {

            Text("Transcribed")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .leading) {
                    Button {
                        pageManager.selectedPage = .main
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(width: 44, height: 52)
                            .background(Color.gray.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                            .padding()
                    }
                }
                .padding(.bottom, 30)
                .padding(.top)
                .background(
                    Color.white
                        .clipShape(.rect(cornerRadii: RectangleCornerRadii(bottomLeading: 40, bottomTrailing: 40)))
                        .ignoresSafeArea()
                )
                .padding(.bottom, 4)
            
            VStack(spacing: 0) {
                if isVideoFile {

                    if let player = player {
                        CustomVideoPlayer(player: player)
                            .frame(height: 200)
                            .cornerRadius(16)
                            .padding(.horizontal)
                            .padding(.top)
                            .padding(.bottom, 24)
                            .overlay {
                                if !playerVM.isPlaying {
                                    Color.black
                                        .mask {
                                            Image(.play)
                                        }
                                        .frame(width: 64, height: 64)
                                        .background(Color.white)
                                        .clipShape(Circle())
                                }
                            }
                            .onTapGesture {
                                playerVM.togglePlayPause()
                            }
                    }
                } else {

                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.1))
                            .frame(height: 200)
                            .padding(.horizontal)
                            .padding(.top)
                            .padding(.bottom, 24)
                        

                        VStack(spacing: 8) {
                            EqualizerView(isPlaying: playerVM.isPlaying)
                            
                        }
                    }
                }
                
                if let summ = file.summery {
                    VStack(spacing: 20) {
                        HStack(spacing: 0) {
                            Text("Summery")
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(.black)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.black)
                                .rotationEffect(.degrees(showSummery ? 90: 0))
                            
                        }
                        
                        if showSummery {
                            Text(summ.trimmingCharacters(in: .whitespaces))
                                .font(.system(size: 16))
                                .foregroundColor(.black)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        showSummery.toggle()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
                
                HStack {
                    Text("Transcript")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    if !isEditMode {
                        HStack(spacing: 8) {
                            Button {
                                showShareSheet = true
                            } label: {
                                Image(.export)
                                    .font(.system(size: 18))
                                    .foregroundColor(.black)
                            }
                            
                            Button {
                                copyToClipboard()
                            } label: {
                                Image(isCopied ? .copyComplete : .copy)
                                    .font(.system(size: 18))
                                    .foregroundColor(.black)
                            }
                            
                            Button {
                                withAnimation {
                                    isEditMode = true
                                }
                            } label: {
                                Image(.edit1)
                                    .font(.system(size: 18))
                                    .foregroundColor(.black)
                            }
                        }
                    } else {

                        Button {
                            withAnimation {
                                isEditMode = false
                                selectedTranscripts.removeAll()
                            }
                        } label: {
                            Text("Cancel")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
                

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(transcripts) { transcript in
                            TranscriptSegmentView(
                                transcript: transcript,
                                isEditMode: isEditMode,
                                isSelected: selectedTranscripts.contains(transcript)
                            ) {
                                if selectedTranscripts.contains(transcript) {
                                    selectedTranscripts.remove(transcript)
                                } else {
                                    selectedTranscripts.insert(transcript)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, isEditMode ? 100 : 40)
                }
                

                if isEditMode {
                    VStack {
                        Button {
                            if !selectedTranscripts.isEmpty {
                                pageManager.selectedTranscripts = Array(selectedTranscripts)
                                pageManager.selectedPage = .editText
                            }
                        } label: {
                            Text("Edit Text")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(selectedTranscripts.isEmpty ? Color.gray : Color.black)
                                .cornerRadius(16)
                        }
                        .disabled(selectedTranscripts.isEmpty)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                    .background(Color.white)
                }
            }
            .background(
                Color.white
                    .clipShape(.rect(cornerRadii: RectangleCornerRadii(topLeading: 40, topTrailing: 40)))
                    .ignoresSafeArea()
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.circleBG)
        .animation(.spring(duration: 0.2), value: showSummery)
        .onAppear {
            setupPlayer()

            if pageManager.selectedPage == .transcription && pageManager.selectedTranscripts.isEmpty {
                isEditMode = false
                selectedTranscripts.removeAll()
            }
            

            if !hasCheckedRateUs && !hasShownRateUs {
                hasCheckedRateUs = true

                if !transcripts.isEmpty {
                    hasShownRateUs = true

                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        showRateUs = true
                    }
                }
            }
        }
        .onDisappear {
            cleanup()
        }
        .onChange(of: pageManager.selectedPage) { _, newPage in

            if newPage == .transcription {
                isEditMode = false
                selectedTranscripts.removeAll()
            }
        }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(activityItems: [getFullTranscriptText()])
                    .presentationDetents([.medium])
            }
            .fullScreenCover(isPresented: $showRateUs) {
                RateUsView()
            }
    }
    
    private var isVideoFile: Bool {
        guard let name = file.name else { return false }
        let videoExtensions = ["mp4", "mov", "avi", "mpeg", "mpg", "m4v"]
        return videoExtensions.contains(where: name.lowercased().hasSuffix)
    }
    
    private func setupPlayer() {
        guard let filePath = file.file else {
            print("❌ TranscriptionView: file.file is nil")
            print("   File name: \(file.name ?? "nil")")
            return
        }
        
        print("═══════════════════════════════════════")
        print("🔍 TranscriptionView: Attempting to load file")
        print("   File name: \(file.name ?? "nil")")
        print("   Saved path: \(filePath)")
        

        let fileExists = FileManager.default.fileExists(atPath: filePath)
        print("   File exists at saved path: \(fileExists)")
        
        if !fileExists {

            if let foundPath = findFileByName(file.name ?? "unknown") {
                print("   ✅ File found by name at: \(foundPath)")
                let fileURL = URL(fileURLWithPath: foundPath)
                player = AVPlayer(url: fileURL)
                playerVM.setupPlayer(player: player)

                file.file = foundPath
                try? viewContext.save()
                print("   ✅ Path updated in Core Data")
                print("═══════════════════════════════════════")
                return
            }
            
            print("❌ File not found anywhere")
            print("═══════════════════════════════════════")
            return
        }
        
        let fileURL = URL(fileURLWithPath: filePath)
        print("✅ TranscriptionView: File found, creating player with URL: \(fileURL)")
        print("═══════════════════════════════════════")
        
        player = AVPlayer(url: fileURL)
        playerVM.setupPlayer(player: player)
    }
    
    private func findFileByName(_ fileName: String) -> String? {
        guard let documentsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        

        let mediaDir = documentsDir.appendingPathComponent("MediaFiles")
        

        let exactPath = mediaDir.appendingPathComponent(fileName).path
        if FileManager.default.fileExists(atPath: exactPath) {
            return exactPath
        }
        

        if let files = try? FileManager.default.contentsOfDirectory(at: mediaDir, includingPropertiesForKeys: nil) {
            for fileURL in files {
                if fileURL.lastPathComponent == fileName {
                    return fileURL.path
                }
            }
        }
        
        return nil
    }
    
    private func cleanup() {
        playerVM.cleanup()
        player = nil
    }
    
    private func getFullTranscriptText() -> String {
        return transcripts.map { $0.text ?? "" }.joined(separator: " ")
    }
    
    private func copyToClipboard() {
        let fullText = getFullTranscriptText()
        UIPasteboard.general.string = fullText
        

        isCopied = true
        

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isCopied = false
        }
    }
}


struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: applicationActivities
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {

    }
}

struct TranscriptSegmentView: View {
    let transcript: Transcript
    let isEditMode: Bool
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {

            if isEditMode {
                Button {
                    onToggle()
                } label: {
                    Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                        .font(.system(size: 20))
                        .foregroundColor(isSelected ? .accentColor : .gray)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {

                if let timecode = transcript.timecode {
                    Text(timecode)
                        .font(.system(size: 14))
                        .foregroundColor(.accent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.accentColor.opacity(0.05))
                        .cornerRadius(8)
                }
                

                if let text = transcript.text {
                    Text(text.trimmingCharacters(in: .whitespacesAndNewlines))
                        .font(.system(size: 16))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

