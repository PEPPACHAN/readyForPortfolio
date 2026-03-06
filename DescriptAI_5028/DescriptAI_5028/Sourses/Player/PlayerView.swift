






import SwiftUI
import AVKit
import AVFoundation
import UIKit

struct PlayerView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var pageManager: PageManager
    let file: File
    
    @StateObject private var playerVM = PlayerViewModel()
    @StateObject private var purchaseManager = PurchaseManager()
    @State private var player: AVPlayer?
    @State private var showDeleteConfirmation = false
    @State private var showRenameFile = false
    @State private var showEnhance = false
    @State private var showProgress = false
    @State private var progressValue: Double = 0.0
    @State private var showChooseSource = false
    @State private var showRateUs = false
    @AppStorage("hasShownRateUs") private var hasShownRateUs = false
    @State private var hasCheckedRateUs = false
    @State private var name = ""
    
    private var actionMode: ActionMode {
        pageManager.playerActionMode
    }
    
    var body: some View {
        VStack(spacing: 0) {

            HStack {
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
                
                Spacer()
                
                Button {

                    if !purchaseManager.subscriptionIsActive {

                        pageManager.selectedPage = .paywall
                        return
                    }
                    

                    if actionMode == .enhance {
                        showEnhance = true
                    } else {

                        if let transcript = file.transcript, !transcript.isEmpty {

                            pageManager.selectedPage = .transcription
                        } else {

                            startTranscription()
                        }
                    }
                } label: {
                    HStack(spacing: 8) {

                        Color.white

                            .frame(width: 20, height: 20)
                            .mask {
                                Image(actionMode == .enhance ? .magicpen : .subtitle)
                                    .resizable()
                                    .frame(width: 20, height: 20)
                            }
                            
                        Text(actionMode == .enhance ? "Enhance" : "Transcribe")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.accentColor)
                    .cornerRadius(24)
                }
            }
            .padding(.trailing)
            .background(
                Color.white
                    .clipShape(.rect(cornerRadii: RectangleCornerRadii(bottomLeading: 40, bottomTrailing: 40)))
                    .ignoresSafeArea()
            )
            .padding(.bottom, 4)
            

            VStackLayout(spacing: 0) {
                VStack(spacing: 24) {

                    if isVideoFile {

                        if let player = player {
                            CustomVideoPlayer(player: player)
                                .frame(height: 320)
                                .cornerRadius(16)
                        }
                    } else {

                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.gray.opacity(0.1))
                                .frame(height: 320)
                            

                            VStack(spacing: 8) {
                                EqualizerView(isPlaying: playerVM.isPlaying)
                                
                            }
                        }
                    }
                    
                    Text(name)
                        .font(.system(size: 22, weight: .medium))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .foregroundColor(.black)
                        .padding(.top, 16)
                    

                    WaveformView(progress: playerVM.progress)
                        .frame(height: 40)
                    

                    HStack {
                        Text(playerVM.currentTime)
                            .font(.system(size: 15))
                            .foregroundColor(.durationFG)
                        
                        Spacer()
                        
                        Text(playerVM.duration)
                            .font(.system(size: 15))
                            .foregroundColor(.durationFG)
                    }
                    .padding(.horizontal, 20)
                }
                .padding()
                
                Spacer()
                

                HStack(spacing: 24) {
                    Button {
                        showDeleteConfirmation = true
                    } label: {
                        Image(.trash)
                            .font(.system(size: 20))
                            .foregroundColor(.black)
                    }
                    
                    Button {
                        playerVM.rewind10()
                    } label: {
                        HStack(spacing: 4) {
                            Image(.backward10Seconds)
                        }
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                        .frame(width: 60, height: 44)
                    }
                    
                    Button {
                        playerVM.togglePlayPause()
                    } label: {
                        Image(playerVM.isPlaying ? .stop : .play)
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                            .frame(width: 64, height: 64)
                            .background(Color.accentColor)
                            .clipShape(Circle())
                    }
                    
                    Button {
                        playerVM.forward10()
                    } label: {
                        HStack(spacing: 4) {
                            Image(.forward10Seconds)
                        }
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                        .frame(width: 60, height: 44)
                    }
                    
                    Button {
                        showRenameFile = true
                    } label: {
                        Image(.edit)
                            .font(.system(size: 20))
                            .foregroundColor(.black)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(
                Color.white
                    .clipShape(.rect(cornerRadii: RectangleCornerRadii(topLeading: 40, topTrailing: 40)))
                    .ignoresSafeArea()
            )
        }
        .background(Color.circleBG)
        .onAppear {
            name = file.name ?? "File"
            setupPlayer()
        }
        .onDisappear {
            cleanup()
        }
        .sheet(isPresented: $showDeleteConfirmation) {
            DeleteConfirmationView {
                deleteFile()
            }
        }
        .sheet(isPresented: $showRenameFile) {
            RenameFileView(currentFileName: file.name ?? "") { newName in
                renameFile(to: newName)
                name = newName
            }
        }
        .sheet(isPresented: $showEnhance) {
            EnhanceView { selectedOptions in
                startEnhancement(with: selectedOptions)
            }
        }
        .fullScreenCover(isPresented: $showProgress) {
            TranscriptionProgressView(progress: $progressValue, fileName: file.name ?? "Unknown")
        }
        .fullScreenCover(isPresented: $showRateUs) {
            RateUsView()
        }
        .onAppear {

            Task {
                purchaseManager.initializePaywallConfiguration()
            }
            

            if !hasCheckedRateUs && !hasShownRateUs {
                hasCheckedRateUs = true
                let status = file.status ?? ""
                if status == "Enhanced" || status == "Completed" {
                    hasShownRateUs = true

                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        showRateUs = true
                    }
                }
            }
        }
    }
    
    private var isVideoFile: Bool {
        guard let name = file.name else { return false }
        let videoExtensions = ["mp4", "mov", "avi", "mpeg", "mpg", "m4v"]
        return videoExtensions.contains(where: name.lowercased().hasSuffix)
    }
    
    private func setupPlayer() {
        guard let filePath = file.file else {
            print("❌ Error: file.file is nil")
            print("   File name: \(file.name ?? "nil")")
            return
        }
        
        print("═══════════════════════════════════════")
        print("🔍 PlayerView: Attempting to load file")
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
        print("✅ File found, creating player with URL: \(fileURL)")
        print("═══════════════════════════════════════")
        
        player = AVPlayer(url: fileURL)
        playerVM.setupPlayer(player: player)
    }
    
    private func cleanup() {

        playerVM.cleanup()
        player = nil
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
    
    private func deleteFile() {

        cleanup()
        

        if let filePath = file.file, FileManager.default.fileExists(atPath: filePath) {
            do {
                try FileManager.default.removeItem(atPath: filePath)
                print("File deleted from cache: \(filePath)")
            } catch {
                print("Error deleting file from cache: \(error.localizedDescription)")
            }
        }
        

        viewContext.delete(file)
        
        do {
            try viewContext.save()

            pageManager.selectedPage = .main
            pageManager.selectedFile = nil
        } catch {
            print("Error deleting file: \(error.localizedDescription)")
        }
    }
    
    private func renameFile(to newName: String) {
        guard let oldFilePath = file.file,
              FileManager.default.fileExists(atPath: oldFilePath) else {
            print("Error: File not found for renaming")
            return
        }
        
        let oldFileURL = URL(fileURLWithPath: oldFilePath)
        let fileExtension = oldFileURL.pathExtension
        let newFileName = newName.hasSuffix(".\(fileExtension)") ? newName : "\(newName).\(fileExtension)"
        

        let directory = oldFileURL.deletingLastPathComponent()
        let newFileURL = directory.appendingPathComponent(newFileName)
        

        if FileManager.default.fileExists(atPath: newFileURL.path) && newFileURL.path != oldFilePath {
            print("Error: File with name '\(newFileName)' already exists")
            return
        }
        

        do {
            try FileManager.default.moveItem(at: oldFileURL, to: newFileURL)
            print("File renamed on device: \(oldFilePath) -> \(newFileURL.path)")
        } catch {
            print("Error renaming file on device: \(error.localizedDescription)")
            return
        }
        

        file.name = newFileName
        file.file = newFileURL.path
        
        do {
            try viewContext.save()
            print("File renamed in Core Data: \(newFileName)")
        } catch {
            print("Error saving renamed file: \(error.localizedDescription)")

            try? FileManager.default.moveItem(at: newFileURL, to: oldFileURL)
        }
    }
    
    private func startTranscription() {
        guard let filePath = file.file,
              FileManager.default.fileExists(atPath: filePath) else {
            print("Error: File not found at path: \(file.file ?? "nil")")
            return
        }
        
        let fileURL = URL(fileURLWithPath: filePath)
        

        showProgress = true
        progressValue = 0.0
        
        let isVideo = isVideoFile
        
        Task {

            await animateProgress(from: 0.0, to: 0.7, speedMultiplier: 1.0)
            

            await animateProgress(from: 0.7, to: 0.95, speedMultiplier: 5.0)
            

            do {
                print("Starting transcription...")
                print("File: \(file.name ?? "unknown")")
                print("Is Video: \(isVideo)")
                
                let _ = try await CleanVoiceAPIManager.shared.transcribeFile(
                    fileURL: fileURL,
                    isVideo: isVideo,
                    file: file,
                    context: viewContext
                )
                
                print("Transcription completed successfully!")
                

                await animateProgress(from: 0.95, to: 1.0, speedMultiplier: 1.0)
                

                try? await Task.sleep(nanoseconds: 500_000_000)
                

                await MainActor.run {
                    showProgress = false
                    pageManager.selectedPage = .transcription
                }
                
            } catch {
                print("Transcription error: \(error.localizedDescription)")
                

                await animateProgress(from: progressValue, to: 1.0, speedMultiplier: 1.0)
                

                await MainActor.run {
                    showProgress = false
                    pageManager.selectedPage = .error
                }
            }
        }
    }
    
    private func startEnhancement(with options: [EnhanceOption]) {
        showProgress = true
        progressValue = 0.0
        
        guard let filePath = file.file,
              FileManager.default.fileExists(atPath: filePath) else {
            print("Error: File not found at path: \(file.file ?? "nil")")
            showProgress = false
            pageManager.selectedPage = .error
            return
        }
        
        let fileURL = URL(fileURLWithPath: filePath)
        let isVideo = isVideoFile
        

        let apiOptions = options.map { EnhanceOptionAPI(title: $0.title, isEnabled: $0.isEnabled) }
        
        Task {

            await animateProgress(from: 0.0, to: 0.7, speedMultiplier: 1.0)
            

            await animateProgress(from: 0.7, to: 0.95, speedMultiplier: 5.0)
            

            do {
                print("Starting enhancement...")
                print("File: \(file.name ?? "unknown")")
                print("Is Video: \(isVideo)")
                print("Selected options: \(options.filter { $0.isEnabled }.map { $0.title })")
                
                try await CleanVoiceAPIManager.shared.enhanceFile(
                    fileURL: fileURL,
                    isVideo: isVideo,
                    enhanceOptions: apiOptions,
                    file: file,
                    context: viewContext
                )
                
                print("Enhancement completed successfully!")
                

                await animateProgress(from: 0.95, to: 1.0, speedMultiplier: 1.0)
                

                try? await Task.sleep(nanoseconds: 500_000_000)
                

                await MainActor.run {
                    showProgress = false
                }
                
            } catch {
                print("Enhancement error: \(error.localizedDescription)")
                

                await animateProgress(from: progressValue, to: 1.0, speedMultiplier: 1.0)
                

                await MainActor.run {
                    showProgress = false
                    pageManager.selectedPage = .error
                }
            }
        }
    }
    
    private func animateProgress(from start: Double, to target: Double, speedMultiplier: Double) async {
        let range = target - start
        let steps = 80
        let increment = range / Double(steps)
        let baseDelay = 0.05
        let delay = baseDelay * speedMultiplier
        
        for i in 0...steps {
            await MainActor.run {
                let newValue = start + (increment * Double(i))
                progressValue = min(newValue, target)
            }
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        }
    }
}

struct EqualizerView: View {
    let isPlaying: Bool
    @State private var heights: [CGFloat] = [30, 40, 50, 40, 30]
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<5, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.accentColor)
                    .frame(width: 4, height: heights[index])
                    .onAppear {
                        if isPlaying {
                            startAnimation(for: index)
                        }
                    }
                    .onChange(of: isPlaying) { _, newValue in
                        if newValue {
                            startAnimation(for: index)
                        }
                    }
            }
        }
    }
    
    private func startAnimation(for index: Int) {
        withAnimation(
            Animation.easeInOut(duration: 0.5)
                .repeatForever()
                .delay(Double(index) * 0.1)
        ) {
            heights[index] = CGFloat.random(in: 20...60)
        }
    }
}

struct CustomVideoPlayer: UIViewControllerRepresentable {
    let player: AVPlayer
    
    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.showsPlaybackControls = false
        return controller
    }
    
    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {

    }
}

struct WaveformView: View {
    let progress: Double
    @State private var heights: [CGFloat] = (0..<50).map { _ in CGFloat.random(in: 8...32) }
    
    var body: some View {
        GeometryReader { geometry in
            let barWidth = (geometry.size.width - CGFloat(49 * 2)) / 50
            let spacing: CGFloat = 2
            
            ZStack(alignment: .leading) {

                HStack(spacing: spacing) {
                    ForEach(0..<50, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: max(barWidth, 1), height: heights[index])
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                

                HStack(spacing: spacing) {
                    ForEach(0..<Int(50 * progress), id: \.self) { index in
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.accentColor)
                            .frame(width: max(barWidth, 1), height: heights[index])
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

#Preview {
    let context = PersistenceController.shared.container.viewContext
    let file = File(context: context)
    file.name = "test.mp3"
    return PlayerView(file: file)
        .environment(\.managedObjectContext, context)
}

