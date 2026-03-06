






import SwiftUI

struct RenameFileView: View {
    @Environment(\.dismiss) private var dismiss
    let currentFileName: String
    let onSave: (String) -> Void
    
    
    @State private var newFileName: String = ""
    @State private var showError = false
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {

            Text("Rename file")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.black)
                .padding(.top, 24)
                .padding(.bottom, 20)
            

            HStack(spacing: 12) {
                Image(.edit)
                    .frame(width: 20, height: 20)
                    .foregroundColor(.gray)
                
                TextField("", text: $newFileName)
                    .font(.system(size: 16))
                    .foregroundColor(.black)
                    .focused($isTextFieldFocused)
                    .onChange(of: newFileName) { _, _ in
                        showError = false
                    }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(showError ? Color.red : Color.inactiveBorder, lineWidth: 1.25)
            )
            .cornerRadius(18)
            .padding(.horizontal, 20)
            .padding(.bottom, showError ? 8 : 20)
            

            if showError {
                HStack {
                    Text("Invalid file name")
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            

            HStack(spacing: 12) {

                Button {
                    dismiss()
                } label: {
                    Text("Cancel")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color.inactiveBorder, lineWidth: 1.25)
                        )
                        .cornerRadius(18)
                }
                

                Button {
                    if newFileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        showError = true
                    } else {
                        onSave(newFileName.trimmingCharacters(in: .whitespacesAndNewlines))
                        dismiss()
                    }
                } label: {
                    Text("Save")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(newFileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.black)
                        .cornerRadius(18)
                }
                .disabled(newFileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .frame(maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea().onTapGesture(perform: { isTextFieldFocused = false }))
        .presentationDetents([.height(260)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(40)
        .onAppear {
            newFileName = currentFileName
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isTextFieldFocused = true
            }
        }
    }
}

#Preview {
    RenameFileView(currentFileName: "Myvoice.mp3", onSave: { _ in })
}

