






import Foundation
import StoreKit
import SwiftUI
import AVFoundation
import Speech


final class AppProperties: ObservableObject {
    static let shared = AppProperties()
    
    @Published var isBuying = false
    @Published var showPayment = 0
    
    let appColorAccent = LinearGradient(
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
    
}

final class PageControl: ObservableObject {
    static let shared = PageControl()
    
    @Published var mainPage = false

    
}


@MainActor
final class PurchaseManager: ObservableObject {
    static let shared = PurchaseManager()
    
    private let productIds = ["com.akhmed.year", "com.akhmed.month", "com.akhmed.week"]
    
    @Published var choice: Int = 0
    @Published var isPurchasedShow: Bool = false
    
    @Published private(set) var products: [Product] = []
    @Published private(set) var purchasedProductIDs = Set<String>()
    
    private var productsLoaded = false
    private var updates: Task<Void, Never>? = nil
    
    init() {
        Task {
            await updatePurchasedProducts()
            do {
                try await loadProducts()
            } catch {
                print(error.localizedDescription)
            }
        }
        self.updates = observeTransactionUpdates()
    }
    
    deinit {
        self.updates?.cancel()
    }
    
    var hasUnlockedPro: Bool {

        return !self.purchasedProductIDs.isEmpty
    }
    
    func loadProducts() async throws {

        guard !self.productsLoaded else { return }
        self.products = try await Product.products(for: productIds).sorted(by: { $0.price > $1.price })
        print(products)
        self.productsLoaded = true
    }
    
    func purchase() async throws {

        let result = try await products[choice].purchase()
        
        switch result {
        case let .success(.verified(transaction)):

            await transaction.finish()
            await self.updatePurchasedProducts()
        case .success(.unverified(_, _)):


            break
        case .pending:


            break
        case .userCancelled:

            break
        @unknown default:
            break
        }
    }
    
    func updatePurchasedProducts() async {

        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else {
                continue
            }
            
            DispatchQueue.main.async {
                if transaction.revocationDate == nil {
                    self.purchasedProductIDs.insert(transaction.productID)
                } else {
                    self.purchasedProductIDs.remove(transaction.productID)
                }
                self.isPurchasedShow = false
            }
        }
    }
    
    private func observeTransactionUpdates() -> Task<Void, Never> {

        Task(priority: .background) {
            for await result in Transaction.updates {
                switch result {
                case .verified(let transaction):
                    await handleVerifiedTransaction(transaction)
                    
                case .unverified(let transaction, let verificationError):
                    print("Transaction unverified: \(transaction.id), error: \(verificationError)")
                }
            }
        }
    }

    private func handleVerifiedTransaction(_ transaction: StoreKit.Transaction) async {
        await updatePurchasedProducts()
        await transaction.finish()
        

    }
}

final class GeneralMethods {
    func formatText(text: String) -> AttributedString {
            var attributedString = AttributedString()
            let lines = text.components(separatedBy: "\n")
            
            for line in lines {
                if line.starts(with: "**") {

                    var title = AttributedString(line.dropFirst(2))
                    title.font = .largeTitle.bold()
                    title.foregroundColor = .primary
                    attributedString.append(title + "\n\n")
                } else if line.starts(with: "*") {

                    var subtitle = AttributedString(line.dropFirst(3))
                    subtitle.font = .title2.bold()
                    subtitle.foregroundColor = .blue
                    attributedString.append(subtitle + "\n\n")
                } else if line.starts(with: ".. ") {

                    var bullet = AttributedString(line.dropFirst(2))
                    bullet.font = .body
                    bullet.foregroundColor = .gray
                    attributedString.append("• " + bullet + "\n")
                } else {

                    var bodyText = AttributedString(line)
                    bodyText.font = .body
                    bodyText.foregroundColor = .primary
                    attributedString.append(bodyText + "\n")
                }
            }
            return attributedString
        }
}

class AudioPlayer: NSObject, ObservableObject, AVAudioPlayerDelegate {
    private var audioPlayer: AVAudioPlayer?
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    private var timer: Timer?
    
    func playAudio(from url: URL) {
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.play()
            isPlaying = true
            startTimer()
        } catch {
            print("Playback error: \(error)")
        }
    }
    
    func stopAudio() {
        audioPlayer?.stop()
        audioPlayer = nil
        isPlaying = false
        stopTimer()
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.currentTime = self?.audioPlayer?.currentTime ?? 0
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        currentTime = 0
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        stopAudio()
    }
}


class AudioRecorder: NSObject, ObservableObject {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Notes.timestamp, ascending: true)],
        animation: .default)
    private var notes: FetchedResults<Notes>
    
    @Published var isRecording = false
    @Published var recordedTime: TimeInterval = 0
    @Published var recordings: [URL] = []
    @Published var recordingSegments: [URL] = []
    @Published var transcript: String = ""
    @Published var language = Locale.current.languageCode ?? "en"
    @Published var folder: Folders?
    
    private var audioRecorder: AVAudioRecorder?
    private var mergedFileURL: URL?
    private var timer: Timer?
    
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "ru"))!
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var currentTranscript: String = ""
    
    private let api = APIService.shared
    
    override init() {
        super.init()
        setupAudioSession()
        loadRecordings()
        requestSpeechAuthorization()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session setup error: \(error)")
        }
    }
    
    private func requestSpeechAuthorization() {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            DispatchQueue.main.async {
                if authStatus != .authorized {
                    print("Speech recognition not authorized")
                }
            }
        }
    }
    

    func startRecording() {
        let newSegment = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString + ".m4a")
        
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100.0,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: newSegment, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.record()
            recordingSegments.append(newSegment)
            isRecording = true
            startTimer()
            startSpeechRecognition()
        } catch {
            print("Recording error: \(error)")
        }
    }
    
    func stopRecording() {
        audioRecorder?.stop()
        audioRecorder = nil
        isRecording = false
        stopTimer()
        stopSpeechRecognition()
    }
    
    func continueRecording() {
        stopRecording()
        startRecording()
    }
    

    func saveRecording() {
        mergeSegments { [weak self] mergedURL in
            guard let self = self, let mergedURL = mergedURL else { return }
            
            let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let destination = docsDir.appendingPathComponent(mergedURL.lastPathComponent)
            print("\(destination.path)")
            
            do {
                try FileManager.default.moveItem(at: mergedURL, to: destination)
                
                api.makeNote(text: transcript, language: language) { result in
                    switch result {
                    case .success(let success):
                        print("\(destination.path)")
                        self.viewContext.performAndWait {
                            let newItem = Notes(context: self.viewContext)
                            
                            newItem.language = self.language
                            newItem.timestamp = Date()
                            newItem.stringBody = success.formattedText
                            newItem.mediaPath = destination.path
                            newItem.noteTitle = success.formattedText.components(separatedBy: "**")[0]
                            newItem.folder = self.folder?.folderName ?? ""
                            
                            do {
                                try self.viewContext.save()
                                self.resetRecording()
                                self.loadRecordings()
                            } catch {
                                print("1. \(error.localizedDescription)")
                                self.resetRecording()
                                self.loadRecordings()
                            }
                            
                        }
                        
                    case .failure(let failure):

                        print("2. \(failure.localizedDescription)")
                        self.resetRecording()
                        self.loadRecordings()
                    }
                }
                
            } catch {
                print("Save error: \(error)")
            }
        }
    }
    
    func deleteRecording() {
        resetRecording()
    }
    
    private func resetRecording() {
        recordingSegments.forEach { try? FileManager.default.removeItem(at: $0) }
        recordingSegments.removeAll()
        mergedFileURL = nil
        recordedTime = 0
        transcript = ""
        currentTranscript = ""
    }
    

    private func mergeSegments(completion: ((URL?) -> Void)? = nil) {
        guard !recordingSegments.isEmpty else {
            completion?(nil)
            return
        }
        
        let composition = AVMutableComposition()
        var currentPosition = CMTime.zero
        
        do {
            for segment in recordingSegments {
                let asset = AVURLAsset(url: segment)
                guard let track = composition.addMutableTrack(
                    withMediaType: .audio,
                    preferredTrackID: kCMPersistentTrackID_Invalid
                ) else { continue }
                
                try track.insertTimeRange(
                    CMTimeRange(start: .zero, duration: asset.duration),
                    of: asset.tracks(withMediaType: .audio)[0],
                    at: currentPosition
                )
                currentPosition = CMTimeAdd(currentPosition, asset.duration)
            }
            
            let exportURL = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString + ".m4a")
            
            guard let exportSession = AVAssetExportSession(
                asset: composition,
                presetName: AVAssetExportPresetAppleM4A
            ) else {
                completion?(nil)
                return
            }
            
            exportSession.outputURL = exportURL
            exportSession.outputFileType = .m4a
            
            exportSession.exportAsynchronously {
                DispatchQueue.main.async {
                    if exportSession.status == .completed {

                        self.recordingSegments.forEach { try? FileManager.default.removeItem(at: $0) }
                        self.recordingSegments = [exportURL]
                        self.mergedFileURL = exportURL
                        completion?(exportURL)
                    } else {
                        print("Export failed: \(exportSession.error?.localizedDescription ?? "Unknown error")")
                        completion?(nil)
                    }
                }
            }
        } catch {
            print("Merge error: \(error)")
            completion?(nil)
        }
    }
    

    private func startSpeechRecognition() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.record, mode: .measurement, options: .duckOthers)
            try AVAudioSession.sharedInstance().setActive(true)
            
            let recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
            recognitionRequest.shouldReportPartialResults = true
            self.recognitionRequest = recognitionRequest
            
            let inputNode = audioEngine.inputNode
            let recordingFormat = inputNode.outputFormat(forBus: 0)
            
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
                self.recognitionRequest?.append(buffer)
            }
            
            audioEngine.prepare()
            try audioEngine.start()
            
            recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("Speech recognition error: \(error)")
                    return
                }
                
                if let result = result {

                    self.currentTranscript = result.bestTranscription.formattedString
                }
            }
        } catch {
            print("Speech recognition setup error: \(error)")
        }
    }
    
    private func stopSpeechRecognition() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        

        if currentTranscript != "" {
            self.transcript += self.currentTranscript + ". "
            self.currentTranscript = ""
            print(transcript)
        }
    }
    

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.recordedTime += 1
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    

    private func loadRecordings() {
        let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        do {
            recordings = try FileManager.default.contentsOfDirectory(
                at: docsDir,
                includingPropertiesForKeys: nil
            ).filter { $0.pathExtension == "m4a" }
        } catch {
            print("Loading error: \(error)")
        }
    }
    
    func deleteRecording(at index: Int) {
        let url = recordings[index]
        do {
            try FileManager.default.removeItem(at: url)
            loadRecordings()
        } catch {
            print("Delete error: \(error)")
        }
    }
}

extension AudioRecorder: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            try? FileManager.default.removeItem(at: recorder.url)
        }
    }
}
