






import SwiftUI

struct ActionSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var pageManager: PageManager
    let file: File?
    
    init(file: File? = nil) {
        self.file = file
    }
    
    var body: some View {
        VStack(spacing: 0) {

            Text("What do you want to do?")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(.black)
                .padding(.top, 32)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
            

            VStack(spacing: 12) {
                ActionOptionRow(
                    title: "Transcribe",
                    icon: .transcriptIcon,
                    showDone: shouldShowDone(for: "Transcribed"),
                    action: {
                        if file?.transcript != nil {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                pageManager.selectedFile = file
                                pageManager.selectedPage = .transcription
                            }
                        } else {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                pageManager.selectedFile = file
                                pageManager.playerActionMode = .transcribe
                                pageManager.selectedPage = .player
                            }
                        }
                    }
                )
                
                ActionOptionRow(
                    title: "Enhance",
                    icon: .enhanceIcon,
                    showDone: shouldShowDone(for: "Enhanced"),
                    action: {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            pageManager.selectedFile = file
                            pageManager.playerActionMode = .enhance
                            pageManager.selectedPage = .player
                        }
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
    }
    
    private func shouldShowDone(for actionStatus: String) -> Bool {
        guard let file = file,
              let status = file.status else {
            return false
        }
        

        if status == "In progress" || status == "Error" {
            return false
        }
        

        if actionStatus == "Transcribed" && status == "Transcribed" {
            return true
        }
        

        if actionStatus == "Enhanced" && status == "Enhanced" {
            return true
        }
        

        if status == "Completed" {
            return true
        }
        
        return false
    }
}

struct ActionOptionRow: View {
    let title: String
    let icon: ImageResource
    let showDone: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(icon)
                    .foregroundColor(.accentColor)
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                Spacer()
                
                if showDone {
                    Text("Done")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.accentColor)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(Color.accentColor.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .padding(.trailing, 10)
                }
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

#Preview {
    ActionSelectionView()
}

