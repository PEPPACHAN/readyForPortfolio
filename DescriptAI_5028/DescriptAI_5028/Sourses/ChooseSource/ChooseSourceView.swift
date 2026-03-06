






import SwiftUI
import PhotosUI

struct ChooseSourceView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var pageManager: PageManager
    @StateObject private var filePicker = FilePickerHelper()
    @Binding var showActionSelection: Bool
    @Binding var selectedFile: File?
    
    init(showActionSelection: Binding<Bool>, selectedFile: Binding<File?> = .constant(nil)) {
        _showActionSelection = showActionSelection
        _selectedFile = selectedFile
    }
    
    var body: some View {
        VStack(spacing: 0) {

            Text("Choose source")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(.black)
                .padding(.top, 32)
                .padding(.bottom, 16)
            

            VStack(spacing: 12) {
                SourceOptionRow(
                    title: "Files",
                    icon: .file,
                    action: {
                        filePicker.showDocumentPicker = true
                    }
                )
                
                SourceOptionRow(
                    title: "Library",
                    icon: .lib,
                    action: {
                        filePicker.isShowPhotoPicker = true
                    }
                )
            }
            .padding(.horizontal, 20)
            
            Spacer()
        }
        .background(Color.white)
        .presentationDetents([.height(200)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(40)
        .background(
            DocumentPicker(isPresented: $filePicker.showDocumentPicker, filePicker: filePicker)
                .frame(width: 0, height: 0)
        )
        .photosPicker(
            isPresented: $filePicker.isShowPhotoPicker,
            selection: $filePicker.selectedPhotoItem,
            matching: .videos
        )
        .onChange(of: filePicker.selectedFileURL) { _, newValue in
            if let url = newValue {

                filePicker.saveFileToCoreData(url: url, context: viewContext)
            }
        }
        .onChange(of: filePicker.selectedVideoURL) { _, newValue in
            if let url = newValue {

                filePicker.saveFileToCoreData(url: url, context: viewContext)
            }
        }
        .onChange(of: filePicker.savedFile) { _, newValue in
            if let savedFile = newValue {
                selectedFile = savedFile
                pageManager.selectedFile = savedFile
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showActionSelection = true
                }
            }
        }
        .onChange(of: filePicker.selectedPhotoItem) { _, _ in
            Task {
                guard let selectedItem = filePicker.selectedPhotoItem else { return }
                

                if let url = try? await selectedItem.loadTransferable(type: MovieFileTransferable.self) {
                    DispatchQueue.main.async {
                        filePicker.selectedVideoURL = url.url
                        filePicker.isShowPhotoPicker = false
                    }
                } else {
                    print("Не удалось загрузить видео из PhotosPicker")
                    DispatchQueue.main.async {
                        filePicker.isShowPhotoPicker = false
                    }
                }
            }
        }
    }
}

struct MovieFileTransferable: Transferable {
    let url: URL
    
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            let tempDirectory = FileManager.default.temporaryDirectory
            let tempURL = tempDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("mov")
            
            try FileManager.default.copyItem(at: received.file, to: tempURL)
            return MovieFileTransferable(url: tempURL)
        }
    }
}

struct SourceOptionRow: View {
    let title: String
    let icon: ImageResource
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(icon)
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
                    .padding(.trailing, 12)
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.inactiveBorder, lineWidth: 1.25)
                    )
            )
        }
    }
}






