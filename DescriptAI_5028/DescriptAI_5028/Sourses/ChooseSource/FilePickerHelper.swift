






import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import CoreData
import AVFoundation
import UIKit

final class FilePickerHelper: ObservableObject {
    @Published var selectedFileURL: URL?
    @Published var selectedVideoURL: URL?
    @Published var showDocumentPicker = false
    @Published var selectedPhotoItem: PhotosPickerItem?
    @Published var isShowPhotoPicker = false
    @Published var savedFile: File?
    
    func saveFileToCoreData(url: URL, context: NSManagedObjectContext) {
        let fileName = url.lastPathComponent
        

        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            print("Error: Could not access Documents directory")
            return
        }
        

        let mediaDirectory = documentsDirectory.appendingPathComponent("MediaFiles", isDirectory: true)
        

        do {
            try FileManager.default.createDirectory(at: mediaDirectory, withIntermediateDirectories: true, attributes: nil)
        } catch {
            print("Error creating media directory: \(error.localizedDescription)")
            return
        }
        

        let cachedFileURL = getUniqueFileName(in: mediaDirectory, originalName: fileName)
        

        do {
            try FileManager.default.copyItem(at: url, to: cachedFileURL)
            print("File copied to cache: \(cachedFileURL.path)")
        } catch {
            print("Error copying file to cache: \(error.localizedDescription)")
            return
        }
        

        Task {
            do {
                let duration = try await getFileDuration(url: cachedFileURL)
                let previewData = try await generatePreview(url: cachedFileURL)
                

                let newFile = File(context: context)
                newFile.name = cachedFileURL.lastPathComponent
                newFile.file = cachedFileURL.path
                newFile.timestamp = Date()
                newFile.duration = Int32(duration)
                newFile.status = "In progress"
                newFile.preview = previewData
                newFile.transcript = nil
                

                try context.save()
                

                let savedPath = newFile.file ?? "nil"
                let fileExists = FileManager.default.fileExists(atPath: savedPath)
                
                print("═══════════════════════════════════════")
                print("✅ File saved to Core Data:")
                print("   Name: \(newFile.name ?? "unknown")")
                print("   Path: \(savedPath)")
                print("   File exists: \(fileExists)")
                print("   Documents dir: \(documentsDirectory.path)")
                print("   Media dir: \(mediaDirectory.path)")
                print("═══════════════════════════════════════")
                
                await MainActor.run {
                    savedFile = newFile
                }
            } catch {
                print("Error getting file duration or saving file: \(error.localizedDescription)")

                try? FileManager.default.removeItem(at: cachedFileURL)
            }
        }
    }
    
    private func getUniqueFileName(in directory: URL, originalName: String) -> URL {
        let fileExtension = (originalName as NSString).pathExtension
        let fileNameWithoutExtension = (originalName as NSString).deletingPathExtension
        
        var finalName = originalName
        var counter = 1
        var fileURL = directory.appendingPathComponent(finalName)
        

        while FileManager.default.fileExists(atPath: fileURL.path) {
            finalName = "\(fileNameWithoutExtension) (\(counter)).\(fileExtension)"
            fileURL = directory.appendingPathComponent(finalName)
            counter += 1
        }
        
        return fileURL
    }
    
    private func getFileDuration(url: URL) async throws -> Int {
        let asset = AVAsset(url: url)
        let duration = try await asset.load(.duration)
        let durationSeconds = CMTimeGetSeconds(duration)
        return Int(durationSeconds)
    }
    
    private func generatePreview(url: URL) async throws -> Data? {
        let fileExtension = url.pathExtension.lowercased()
        let videoExtensions = ["mp4", "mov", "avi", "mpeg", "mpg", "m4v"]
        let audioExtensions = ["mp3", "wav", "aiff", "m4a"]
        
        if videoExtensions.contains(fileExtension) {

            return try await generateVideoThumbnail(url: url)
        } else if audioExtensions.contains(fileExtension) {

            return generateAudioThumbnail()
        }
        
        return nil
    }
    
    private func generateVideoThumbnail(url: URL) async throws -> Data {
        let asset = AVAsset(url: url)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        imageGenerator.requestedTimeToleranceBefore = .zero
        imageGenerator.requestedTimeToleranceAfter = .zero
        imageGenerator.maximumSize = CGSize(width: 400, height: 400)
        

        let time = CMTime(seconds: 0, preferredTimescale: 600)
        
        do {
            let cgImage = try await imageGenerator.image(at: time).image
            let uiImage = UIImage(cgImage: cgImage)
            

            guard let imageData = uiImage.jpegData(compressionQuality: 0.6) else {
                throw NSError(domain: "PreviewGeneration", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to convert image to data"])
            }
            
            return imageData
        } catch {
            print("Error generating video thumbnail: \(error.localizedDescription)")

            return generateAudioThumbnail() ?? Data()
        }
    }
    
    private func generateAudioThumbnail() -> Data? {

        let size = CGSize(width: 200, height: 200)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        let image = renderer.image { context in

            UIColor.gray.withAlphaComponent(0.2).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            

            let barWidth: CGFloat = 8
            let barSpacing: CGFloat = 4
            let centerX = size.width / 2
            let centerY = size.height / 2
            let totalWidth = (barWidth * 5) + (barSpacing * 4)
            let startX = centerX - totalWidth / 2
            
            UIColor.systemPurple.setFill()
            
            for i in 0..<5 {
                let x = startX + CGFloat(i) * (barWidth + barSpacing)
                let height = CGFloat.random(in: 40...120)
                let y = centerY - height / 2
                let rect = CGRect(x: x, y: y, width: barWidth, height: height)
                context.cgContext.fill(rect)
            }
        }
        
        return image.jpegData(compressionQuality: 0.7)
    }
}

struct DocumentPicker: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    @ObservedObject var filePicker: FilePickerHelper
    
    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {

        if isPresented && !context.coordinator.isPickerPresented {
            context.coordinator.isPickerPresented = true
            
            var contentTypes: [UTType] = [
                .audio,
                .movie,
                .mpeg4Movie,
                .quickTimeMovie,
                .avi,
                .mpeg,
                .mp3,
                .wav,
                .aiff
            ]
            
            if let m4a = UTType(filenameExtension: "m4a") {
                contentTypes.append(m4a)
            }
            if let m4v = UTType(filenameExtension: "m4v") {
                contentTypes.append(m4v)
            }
            
            let documentPicker = UIDocumentPickerViewController(forOpeningContentTypes: contentTypes, asCopy: true)
            documentPicker.delegate = context.coordinator
            documentPicker.allowsMultipleSelection = false
            
            DispatchQueue.main.async {
                uiViewController.present(documentPicker, animated: true)
            }
        } else if !isPresented {

            context.coordinator.isPickerPresented = false
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPicker
        var isPickerPresented = false
        
        init(_ parent: DocumentPicker) {
            self.parent = parent
        }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else {
                isPickerPresented = false
                parent.isPresented = false
                return
            }
            

            let fileExtension = url.pathExtension.lowercased()
            let allowedExtensions = ["mp3", "wav", "aiff", "m4a", "mp4", "mov", "avi", "mpeg", "mpg", "m4v"]
            
            if allowedExtensions.contains(fileExtension) {
                parent.filePicker.selectedFileURL = url
            } else {
                print("Unsupported file type: \(fileExtension)")
            }
            
            isPickerPresented = false
            parent.isPresented = false
        }
        
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            isPickerPresented = false
            parent.isPresented = false
        }
    }
}

