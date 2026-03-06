import SwiftUI
import PhotosUI


struct AccessCameraView: UIViewControllerRepresentable {
    
    @Binding var selectedImage: UIImage?
        let isGallery: Bool
        @Environment(\.presentationMode) var isPresented
        var dismissFunction: () -> Void
        func makeUIViewController(context: Context) -> UIImagePickerController {
            let imagePicker = UIImagePickerController()
           
            if isGallery {
                imagePicker.sourceType = .photoLibrary
            } else {
                imagePicker.sourceType = .camera
                
            }
            imagePicker.allowsEditing = true
            imagePicker.delegate = context.coordinator
           
            return imagePicker
        }
        
        func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {
            
        }
        
        func makeCoordinator() -> Coordinator {
            return Coordinator(picker: self)
        }
    }


    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        var picker: AccessCameraView
        
        init(picker: AccessCameraView) {
            self.picker = picker
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            print("picker SHOULD BE DISMISSED")
            self.picker.dismissFunction()
            self.picker.isPresented.wrappedValue.dismiss()
        }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            guard let selectedImage = info[.editedImage] as? UIImage else { return }
            print("picker probleb:\(self.picker.isPresented)")
            self.picker.selectedImage = selectedImage

          
        }
}
