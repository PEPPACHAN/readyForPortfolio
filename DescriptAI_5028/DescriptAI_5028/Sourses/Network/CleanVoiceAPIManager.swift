






import Foundation
import AVFoundation
import CoreData
import UIKit


struct EnhanceOptionAPI {
    let title: String
    let isEnabled: Bool
}

struct TaskResponse: Codable {
    let taskId: String
    
    enum CodingKeys: String, CodingKey {
        case taskId = "task_id"
    }
}

struct TaskStatusResponse: Codable {
    let status: String
}

struct TranscriptionSegment: Codable {
    let start: Double
    let end: Double
    let text: String
    let speaker: String?
    
    enum CodingKeys: String, CodingKey {
        case start
        case end
        case text
        case speaker
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        start = try container.decode(Double.self, forKey: .start)
        end = try container.decode(Double.self, forKey: .end)
        text = try container.decode(String.self, forKey: .text)
        speaker = try? container.decode(String.self, forKey: .speaker)
    }
}

struct Summary: Codable {
    let topics: String?
    let actionItems: String?
    let oneTopic: String?
    
    enum CodingKeys: String, CodingKey {
        case topics
        case actionItems = "action_items"
        case oneTopic = "one_topic"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        topics = try? container.decode(String.self, forKey: .topics)
        actionItems = try? container.decode(String.self, forKey: .actionItems)
        oneTopic = try? container.decode(String.self, forKey: .oneTopic)
    }
}

struct TranscriptionResult: Codable {
    let summary: Summary?
    let transcription: [TranscriptionSegment]
    
    enum CodingKeys: String, CodingKey {
        case summary
        case transcription
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        

        if container.contains(.summary) {
            do {
                summary = try container.decode(Summary.self, forKey: .summary)
                print("✅ Summary decoded successfully")
                if let summary = summary {
                    print("   - oneTopic: \(summary.oneTopic ?? "nil")")
                    print("   - topics: \(summary.topics ?? "nil")")
                    print("   - actionItems: \(summary.actionItems ?? "nil")")
                }
            } catch {
                print("❌ Failed to decode summary: \(error)")
                if let decodingError = error as? DecodingError {
                    switch decodingError {
                    case .keyNotFound(let key, let context):
                        print("   Missing key: \(key.stringValue) in \(context.debugDescription)")
                    case .typeMismatch(let type, let context):
                        print("   Type mismatch: expected \(type) in \(context.debugDescription)")
                    case .valueNotFound(let type, let context):
                        print("   Value not found: \(type) in \(context.debugDescription)")
                    case .dataCorrupted(let context):
                        print("   Data corrupted: \(context.debugDescription)")
                    @unknown default:
                        print("   Unknown decoding error")
                    }
                }
                summary = nil
            }
        } else {
            print("⚠️ Summary key not found in JSON response")
            summary = nil
        }
        

        if let transcriptionArray = try? container.decode([TranscriptionSegment].self, forKey: .transcription) {
            transcription = transcriptionArray
        } else {

            transcription = []
        }
    }
}

final class CleanVoiceAPIManager {
    static let shared = CleanVoiceAPIManager()
    
    private let baseURL = APIConfig.cleanVoiceBaseURL
    private let apiKey = APIConfig.cleanVoiceAPIKey
    private let processingEndpoint = APIConfig.processingEndpoint
    
    private init() {}
    

    private func extractAudioFromVideo(videoURL: URL) async throws -> URL {
        print("🎬 Extracting audio from video...")
        
        let asset = AVAsset(url: videoURL)
        

        let audioTracks = try await asset.loadTracks(withMediaType: .audio)
        guard !audioTracks.isEmpty else {
            throw APIError.noAudioTrack
        }
        

        let tempDirectory = FileManager.default.temporaryDirectory
        let audioFileName = "\(UUID().uuidString)_audio.m4a"
        let audioURL = tempDirectory.appendingPathComponent(audioFileName)
        

        if FileManager.default.fileExists(atPath: audioURL.path) {
            try? FileManager.default.removeItem(at: audioURL)
        }
        

        let composition = AVMutableComposition()
        guard let audioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            throw APIError.audioExtractionFailed
        }
        

        let sourceAudioTrack = audioTracks[0]
        let timeRange = try await sourceAudioTrack.load(.timeRange)
        try audioTrack.insertTimeRange(timeRange, of: sourceAudioTrack, at: .zero)
        

        guard let exportSession = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetAppleM4A) else {
            throw APIError.audioExtractionFailed
        }
        
        exportSession.outputURL = audioURL
        exportSession.outputFileType = .m4a
        
        await exportSession.export()
        
        guard exportSession.status == .completed else {
            if let error = exportSession.error {
                throw error
            }
            throw APIError.audioExtractionFailed
        }
        
        print("✅ Audio extracted successfully: \(audioURL.lastPathComponent)")
        return audioURL
    }
    

    func uploadFileForTranscription(fileURL: URL, isVideo: Bool) async throws -> String {
        let endpoint = APIConfig.transcriptionEndpoint
        
        print("═══════════════════════════════════════")
        print("🚀 Starting transcription upload")
        print("🔗 Request URL: \(endpoint)")
        print("🔑 API Key: \(apiKey.prefix(15))...")
        print("📤 Original file: \(fileURL.lastPathComponent)")
        print("🎬 Is Video: \(isVideo)")
        print("═══════════════════════════════════════")
        

        var audioURL: URL = fileURL
        var shouldCleanupAudio = false
        
        if isVideo {
            audioURL = try await extractAudioFromVideo(videoURL: fileURL)
            shouldCleanupAudio = true
        }
        
        defer {

            if shouldCleanupAudio {
                try? FileManager.default.removeItem(at: audioURL)
            }
        }
        
        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        

        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"is_video\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(false)".data(using: .utf8)!)
        body.append("\r\n".data(using: .utf8)!)
        


        let audioProcessingFields: [(String, Bool)] = [
            ("rm_long_silence", false),
            ("rm_stutters", false),
            ("rm_fillers", false),
            ("rm_mouth_sounds", false),
            ("remove_noise", false),
            ("normalize", false),
            ("sound_studio", false)
        ]
        
        for (fieldName, fieldValue) in audioProcessingFields {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(fieldName)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(fieldValue)".data(using: .utf8)!)
            body.append("\r\n".data(using: .utf8)!)
        }
        

        let fileName = audioURL.lastPathComponent
        let fileExtension = audioURL.pathExtension.lowercased()
        let fileData = try Data(contentsOf: audioURL)
        print("📦 Audio file size: \(fileData.count) bytes")
        print("📦 Audio file name: \(fileName)")
        

        let contentType: String
        switch fileExtension {
        case "m4a":
            contentType = "audio/m4a"
        case "mp3":
            contentType = "audio/mpeg"
        case "wav":
            contentType = "audio/wav"
        case "aiff", "aif":
            contentType = "audio/aiff"
        default:
            contentType = "audio/m4a"
        }
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(contentType)\r\n\r\n".data(using: .utf8)!)
        body.append(fileData)
        body.append("\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        print("📦 Request body size: \(body.count) bytes")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        print("📥 Response status: \(httpResponse.statusCode)")
        print("📋 Response headers: \(httpResponse.allHeaderFields)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            print("❌ API Error: Status code \(httpResponse.statusCode)")
            print("📡 Request URL: \(request.url?.absoluteString ?? "unknown")")
            if let errorString = String(data: data, encoding: .utf8) {
                print("📥 Error response: \(errorString)")
            }
            throw APIError.serverError(httpResponse.statusCode)
        }
        
        if let responseString = String(data: data, encoding: .utf8) {
            print("✅ Success response: \(responseString)")
        }
        
        let taskResponse = try JSONDecoder().decode(TaskResponse.self, from: data)
        print("✅ Task ID: \(taskResponse.taskId)")
        return taskResponse.taskId
    }
    

    func getTaskStatus(taskId: String) async throws -> String {
        let endpoint = "\(baseURL)/task/status/\(taskId)"
        print("🔍 Checking task status: \(endpoint)")
        
        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        print("📥 Status response code: \(httpResponse.statusCode)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            if let errorString = String(data: data, encoding: .utf8) {
                print("❌ Status error response: \(errorString)")
            }
            throw APIError.serverError(httpResponse.statusCode)
        }
        
        if let responseString = String(data: data, encoding: .utf8) {
            print("📋 Status response: \(responseString)")
        }
        
        let statusResponse = try JSONDecoder().decode(TaskStatusResponse.self, from: data)
        return statusResponse.status
    }
    

    func getTranscriptionResult(taskId: String) async throws -> TranscriptionResult {
        let endpoint = "\(baseURL)/task/result/\(taskId)"
        print("📥 Getting transcription result: \(endpoint)")
        
        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        print("📥 Result response code: \(httpResponse.statusCode)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            if let errorString = String(data: data, encoding: .utf8) {
                print("❌ Result error response: \(errorString)")
            }
            throw APIError.serverError(httpResponse.statusCode)
        }
        

        guard let jsonString = String(data: data, encoding: .utf8) else {
            throw APIError.invalidResponse
        }
        
        print("═══════════════════════════════════════")
        print("✅ Transcription Result JSON:")
        print(jsonString)
        print("═══════════════════════════════════════")
        

        if let jsonData = jsonString.data(using: .utf8),
           let jsonObject = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
            if let summaryDict = jsonObject["summary"] as? [String: Any] {
                print("📋 Summary found in JSON:")
                print("   - one_topic: \(summaryDict["one_topic"] ?? "nil")")
                print("   - topics: \(summaryDict["topics"] ?? "nil")")
                print("   - action_items: \(summaryDict["action_items"] ?? "nil")")
            } else {
                print("⚠️ Summary key exists but is not a dictionary: \(jsonObject["summary"] ?? "nil")")
            }
        }
        

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        do {
            let result = try decoder.decode(TranscriptionResult.self, from: data)
            

            if let summary = result.summary {
                print("📝 Summary decoded:")
                print("   - oneTopic: \(summary.oneTopic ?? "nil")")
                print("   - topics: \(summary.topics ?? "nil")")
                print("   - actionItems: \(summary.actionItems ?? "nil")")
            } else {
                print("⚠️ Summary is nil after decoding")
            }
            print("📝 Transcription segments: \(result.transcription.count)")
            
            return result
        } catch {
            print("❌ Decoding error: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
            if let decodingError = error as? DecodingError {
                switch decodingError {
                case .keyNotFound(let key, let context):
                    print("❌ Missing key: \(key.stringValue) in \(context.debugDescription)")
                case .typeMismatch(let type, let context):
                    print("❌ Type mismatch: expected \(type) in \(context.debugDescription)")
                case .valueNotFound(let type, let context):
                    print("❌ Value not found: \(type) in \(context.debugDescription)")
                case .dataCorrupted(let context):
                    print("❌ Data corrupted: \(context.debugDescription)")
                @unknown default:
                    print("❌ Unknown decoding error")
                }
            }
            throw APIError.invalidResponse
        }
    }
    

    func transcribeFile(fileURL: URL, isVideo: Bool, file: File, context: NSManagedObjectContext) async throws -> TranscriptionResult {

        print("Step 1: Uploading file...")
        let taskId = try await uploadFileForTranscription(fileURL: fileURL, isVideo: isVideo)
        print("Task ID received: \(taskId)")
        

        file.taskID = taskId
        try? context.save()
        

        print("Step 2: Checking status...")
        var status = "started"
        while status == "started" {
            try await Task.sleep(nanoseconds: 10_000_000_000)
            status = try await getTaskStatus(taskId: taskId)
            print("Current status: \(status)")
            
            if status == "failure" {
                throw APIError.processingFailed
            }
        }
        

        if status == "completed" {
            print("Step 3: Getting transcription result...")
            let result = try await getTranscriptionResult(taskId: taskId)
            

            saveTranscriptionToCoreData(result: result, file: file, context: context)
            
            return result
        } else {
            throw APIError.unknownStatus(status)
        }
    }
    

    private func saveTranscriptionToCoreData(result: TranscriptionResult, file: File, context: NSManagedObjectContext) {

        let fullText = result.transcription.map { $0.text.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        file.transcript = fullText
        


        if let summary = result.summary {

            if let oneTopic = summary.oneTopic, !oneTopic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let trimmedTopic = oneTopic.trimmingCharacters(in: .whitespacesAndNewlines)
                file.summery = trimmedTopic
                print("✅ Summary (one_topic) saved to Core Data (\(trimmedTopic.count) characters)")
            } else {

                var summaryText = ""
                
                if let topics = summary.topics, !topics.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    summaryText = topics.trimmingCharacters(in: .whitespacesAndNewlines)
                }
                
                if let actionItems = summary.actionItems, !actionItems.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    if !summaryText.isEmpty {
                        summaryText += "\n\n"
                    }
                    summaryText += actionItems.trimmingCharacters(in: .whitespacesAndNewlines)
                }
                
                file.summery = summaryText.isEmpty ? nil : summaryText
                if let savedSummary = file.summery {
                    print("✅ Summary (topics/actionItems) saved to Core Data (\(savedSummary.count) characters)")
                } else {
                    print("⚠️ Summary was empty after processing")
                }
            }
        } else {
            file.summery = nil
            print("⚠️ No summary in API response")
        }
        

        let currentStatus = file.status ?? "In progress"
        if currentStatus == "In progress" {
            file.status = "Transcribed"
        } else if currentStatus == "Enhanced" {
            file.status = "Completed"
        } else {
            file.status = "Transcribed"
        }
        

        if let existingTranscripts = file.trans as? Set<Transcript> {
            for transcript in existingTranscripts {
                context.delete(transcript)
            }
        }
        

        for segment in result.transcription {
            let transcript = Transcript(context: context)

            transcript.text = segment.text.trimmingCharacters(in: .whitespacesAndNewlines)
            transcript.timecode = formatTimecode(start: segment.start, end: segment.end)
            transcript.file = file
        }
        
        do {
            try context.save()
            print("✅ Transcription saved to Core Data")
        } catch {
            print("❌ Error saving transcription: \(error.localizedDescription)")
        }
    }
    
        private func formatTimecode(start: Double, end: Double) -> String {
            let startMinutes = Int(start) / 60
            let startSeconds = Int(start) % 60
            let endMinutes = Int(end) / 60
            let endSeconds = Int(end) % 60
            
            return String(format: "%02d:%02d - %02d:%02d", startMinutes, startSeconds, endMinutes, endSeconds)
        }
    

    func uploadFileForEnhancement(
        fileURL: URL,
        isVideo: Bool,
        enhanceOptions: [EnhanceOptionAPI]
    ) async throws -> String {
        print("═══════════════════════════════════════")
        print("🚀 Starting enhancement upload")
        print("🔗 Request URL: \(processingEndpoint)")
        print("🔑 API Key: \(apiKey.prefix(15))...")
        print("📤 Original file: \(fileURL.lastPathComponent)")
        print("🎬 Is Video: \(isVideo)")
        print("═══════════════════════════════════════")
        

        var audioURL: URL = fileURL
        var shouldCleanupAudio = false
        
        if isVideo {
            audioURL = try await extractAudioFromVideo(videoURL: fileURL)
            shouldCleanupAudio = true
        }
        
        defer {

            if shouldCleanupAudio {
                try? FileManager.default.removeItem(at: audioURL)
                print("🗑️ Temporary audio file removed: \(audioURL.lastPathComponent)")
            }
        }
        
        guard let url = URL(string: processingEndpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        

        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"is_video\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(false)".data(using: .utf8)!)
        body.append("\r\n".data(using: .utf8)!)
        

        let rmLongSilence = enhanceOptions.contains { $0.title == "Minimize extended pauses" && $0.isEnabled }
        let rmStutters = enhanceOptions.contains { $0.title == "Limit the repetition of words" && $0.isEnabled }
        let rmFillers = enhanceOptions.contains { $0.title == "Remove filler words" && $0.isEnabled }
        let removeNoise = enhanceOptions.contains { $0.title == "Diminish background noise" && $0.isEnabled }
        let soundStudio = enhanceOptions.contains { $0.title == "Improve audio quality" && $0.isEnabled }
        

        let audioProcessingFields: [(String, Bool)] = [
            ("rm_long_silence", rmLongSilence),
            ("rm_stutters", rmStutters),
            ("rm_fillers", rmFillers),
            ("rm_mouth_sounds", false),
            ("remove_noise", removeNoise),
            ("normalize", false),
            ("sound_studio", soundStudio)
        ]
        
        for (fieldName, fieldValue) in audioProcessingFields {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(fieldName)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(fieldValue)".data(using: .utf8)!)
            body.append("\r\n".data(using: .utf8)!)
        }
        

        let fileName = audioURL.lastPathComponent
        let fileExtension = audioURL.pathExtension.lowercased()
        let fileData = try Data(contentsOf: audioURL)
        print("📦 Audio file size: \(fileData.count) bytes")
        print("📦 Audio file name: \(fileName)")
        
        let contentType: String
        switch fileExtension {
        case "m4a":
            contentType = "audio/m4a"
        case "mp3":
            contentType = "audio/mpeg"
        case "wav":
            contentType = "audio/wav"
        case "aiff", "aif":
            contentType = "audio/aiff"
        default:
            contentType = "audio/m4a"
        }
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(contentType)\r\n\r\n".data(using: .utf8)!)
        body.append(fileData)
        body.append("\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        print("📦 Request body size: \(body.count) bytes")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        print("📥 Response status: \(httpResponse.statusCode)")
        print("📋 Response headers: \(httpResponse.allHeaderFields)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            print("❌ API Error: Status code \(httpResponse.statusCode)")
            print("📡 Request URL: \(request.url?.absoluteString ?? "unknown")")
            if let errorString = String(data: data, encoding: .utf8) {
                print("📥 Error response: \(errorString)")
            }
            throw APIError.serverError(httpResponse.statusCode)
        }
        
        if let responseString = String(data: data, encoding: .utf8) {
            print("✅ Success response: \(responseString)")
        }
        
        let taskResponse = try JSONDecoder().decode(TaskResponse.self, from: data)
        print("✅ Task ID: \(taskResponse.taskId)")
        return taskResponse.taskId
    }
    

    func enhanceFile(
        fileURL: URL,
        isVideo: Bool,
        enhanceOptions: [EnhanceOptionAPI],
        file: File,
        context: NSManagedObjectContext
    ) async throws {

        print("Step 1: Uploading file for enhancement...")
        let taskId = try await uploadFileForEnhancement(
            fileURL: fileURL,
            isVideo: isVideo,
            enhanceOptions: enhanceOptions
        )
        print("Task ID received: \(taskId)")
        

        file.taskID = taskId
        try? context.save()
        

        print("Step 2: Checking status...")
        var status = "started"
        while status == "started" {
            try await Task.sleep(nanoseconds: 10_000_000_000)
            status = try await getTaskStatus(taskId: taskId)
            print("Current status: \(status)")
            
            if status == "failure" {
                throw APIError.processingFailed
            }
        }
        

        if status == "completed" {
            print("Step 3: Getting enhanced audio...")
            

            let enhancedAudioURL = try await getEnhancedAudioResult(taskId: taskId)
            

            try await replaceOriginalFileWithEnhanced(
                originalFileURL: fileURL,
                enhancedAudioURL: enhancedAudioURL,
                file: file,
                context: context
            )
            

            let currentStatus = file.status ?? "In progress"
            if currentStatus == "In progress" {
                file.status = "Enhanced"
            } else if currentStatus == "Transcribed" {
                file.status = "Completed"
            } else {
                file.status = "Enhanced"
            }
            
            try context.save()
            print("✅ File status updated to: \(file.status ?? "unknown")")
        } else {
            throw APIError.unknownStatus(status)
        }
    }
    

    private func getEnhancedAudioResult(taskId: String) async throws -> URL {
        let endpoint = "\(baseURL)/task/result/\(taskId)"
        print("📥 Getting enhanced audio result: \(endpoint)")
        
        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        print("📥 Result response code: \(httpResponse.statusCode)")
        
        guard (200...299).contains(httpResponse.statusCode) else {
            if let errorString = String(data: data, encoding: .utf8) {
                print("❌ Result error response: \(errorString)")
            }
            throw APIError.serverError(httpResponse.statusCode)
        }
        

        let tempAudioURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("m4a")
        
        try data.write(to: tempAudioURL)
        print("✅ Enhanced audio saved to temporary file: \(tempAudioURL.lastPathComponent)")
        print("📦 Audio file size: \(data.count) bytes")
        
        return tempAudioURL
    }
    

    private func replaceOriginalFileWithEnhanced(
        originalFileURL: URL,
        enhancedAudioURL: URL,
        file: File,
        context: NSManagedObjectContext
    ) async throws {
        print("🔄 Replacing original file with enhanced audio...")
        print("   Original: \(originalFileURL.lastPathComponent)")
        print("   Enhanced: \(enhancedAudioURL.lastPathComponent)")
        

        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            throw APIError.audioExtractionFailed
        }
        
        let mediaDirectory = documentsDirectory.appendingPathComponent("MediaFiles", isDirectory: true)
        

        let originalFileName = originalFileURL.lastPathComponent
        let fileNameWithoutExtension = (originalFileName as NSString).deletingPathExtension
        let newFileName = "\(fileNameWithoutExtension).m4a"
        let newFileURL = mediaDirectory.appendingPathComponent(newFileName)
        

        if let originalFilePath = file.file,
           FileManager.default.fileExists(atPath: originalFilePath) {
            do {
                try FileManager.default.removeItem(atPath: originalFilePath)
                print("✅ Original file deleted: \(originalFilePath)")
            } catch {
                print("⚠️ Warning: Could not delete original file: \(error.localizedDescription)")
            }
        }
        

        do {

            try FileManager.default.createDirectory(at: mediaDirectory, withIntermediateDirectories: true, attributes: nil)
            

            if FileManager.default.fileExists(atPath: newFileURL.path) {
                try FileManager.default.removeItem(at: newFileURL)
            }
            

            try FileManager.default.copyItem(at: enhancedAudioURL, to: newFileURL)
            print("✅ Enhanced audio saved to: \(newFileURL.path)")
            

            guard FileManager.default.fileExists(atPath: newFileURL.path) else {
                throw APIError.audioExtractionFailed
            }
            

            try await Task.sleep(nanoseconds: 100_000_000)
            

            file.file = newFileURL.path
            file.name = newFileName
            

            do {

                let duration = try await getFileDuration(url: newFileURL)
                file.duration = Int32(duration)
                print("✅ File duration updated: \(duration) seconds")
            } catch {
                print("⚠️ Warning: Could not load duration: \(error.localizedDescription)")

            }
            

            do {
                let previewData = try await generateAudioPreview(for: newFileURL)
                file.preview = previewData
                print("✅ Preview generated for enhanced audio")
            } catch {
                print("⚠️ Warning: Could not generate preview: \(error.localizedDescription)")

            }
            
        } catch {
            print("❌ Error replacing file: \(error.localizedDescription)")
            throw error
        }
    }
    

    private func getFileDuration(url: URL) async throws -> Int {
        let asset = AVAsset(url: url)
        let duration = try await asset.load(.duration)
        let durationSeconds = CMTimeGetSeconds(duration)
        
        guard durationSeconds.isFinite && !durationSeconds.isNaN && durationSeconds > 0 else {
            throw APIError.audioExtractionFailed
        }
        
        return Int(durationSeconds)
    }
    

    private func generateAudioPreview(for audioURL: URL) async throws -> Data {

        let size = CGSize(width: 200, height: 200)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        let image = renderer.image { context in
            let rect = CGRect(origin: .zero, size: size)
            

            UIColor.gray.withAlphaComponent(0.2).setFill()
            context.fill(rect)
            

            if let soundIcon = UIImage(named: "sound") {

                let iconSize = CGSize(width: 80, height: 80)
                let iconRect = CGRect(
                    x: (size.width - iconSize.width) / 2,
                    y: (size.height - iconSize.height) / 2,
                    width: iconSize.width,
                    height: iconSize.height
                )
                

                soundIcon.draw(in: iconRect)
            } else {

                let config = UIImage.SymbolConfiguration(pointSize: 60, weight: .regular)
                if let systemIcon = UIImage(systemName: "speaker.wave.2.fill", withConfiguration: config) {
                    let iconSize = CGSize(width: 80, height: 80)
                    let iconRect = CGRect(
                        x: (size.width - iconSize.width) / 2,
                        y: (size.height - iconSize.height) / 2,
                        width: iconSize.width,
                        height: iconSize.height
                    )
                    systemIcon.draw(in: iconRect)
                }
            }
        }
        
        return image.pngData() ?? Data()
    }
    }

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int)
    case processingFailed
    case unknownStatus(String)
    case noAudioTrack
    case audioExtractionFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response"
        case .serverError(let code):
            return "Server error with code: \(code)"
        case .processingFailed:
            return "Processing failed"
        case .unknownStatus(let status):
            return "Unknown status: \(status)"
        case .noAudioTrack:
            return "Video file has no audio track"
        case .audioExtractionFailed:
            return "Failed to extract audio from video"
        }
    }
}

