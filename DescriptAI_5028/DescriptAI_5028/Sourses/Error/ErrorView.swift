






import SwiftUI
import PhotosUI

struct ErrorView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var pageManager: PageManager
    let file: File
    @State private var showChooseSource = false
    @StateObject private var filePicker = FilePickerHelper()
    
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
            }
            .background(Color.white)
            
            Spacer()
            

            VStack(spacing: 24) {

                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.red)
                

                Text("Unable to process this file")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                
                Text("This file may be corrupted or unsupported. Please upload it again.")
                    .font(.system(size: 16))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            

            VStack(spacing: 12) {
                Button {
                    showChooseSource = true
                } label: {
                    Text("Re-upload file")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.accentColor)
                        .cornerRadius(16)
                }
                
                Button {
                    deleteFile()
                } label: {
                    Text("Delete file")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.deleteBG)
                        .cornerRadius(16)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
            .sheet(isPresented: $showChooseSource) {
                ChooseSourceView(showActionSelection: .constant(false), selectedFile: .constant(nil))
                    .onDisappear {

                        if pageManager.selectedFile != nil {
                            pageManager.selectedPage = .player
                        }
                    }
            }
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
                    pageManager.selectedFile = savedFile

                    pageManager.selectedPage = .player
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
                        DispatchQueue.main.async {
                            filePicker.isShowPhotoPicker = false
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.circleBG)
    }
    
    private func deleteFile() {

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
}

