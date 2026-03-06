






import SwiftUI
import CoreData
import AVFoundation

struct FileRowView: View {
    @EnvironmentObject private var pageManager: PageManager
    let file: File
    let onTap: () -> Void
    
    init(file: File, onTap: @escaping () -> Void = {}) {
        self.file = file
        self.onTap = onTap
    }
    
    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(spacing: 12) {

                thumbnailView
                    .frame(width: 80, height: 80)
                    .cornerRadius(20)
                

                VStack(alignment: .leading, spacing: 8) {
                    Text(file.name ?? "Unknown")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        Image(systemName: "clock")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                        
                        Text(formatDuration(file.duration))
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        
                        StatusBadge(status: FileStatus(rawValue: file.status ?? "In progress") ?? .inProgress)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 36, height: 36)
                    .foregroundColor(.black)
            }
            .padding(4)
            .background(Color.white)
            .cornerRadius(24)
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.inactiveBorder, lineWidth: 1.25)
            }
        }
    }
    
    @ViewBuilder
    private var thumbnailView: some View {
        if let previewData = file.preview,
           let uiImage = UIImage(data: previewData) {

            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {

            ZStack {
                Color.gray.opacity(0.2)
                
                Image(.sound)
            }
        }
    }
    
    private var isVideoFile: Bool {
        guard let name = file.name else { return false }
        let videoExtensions = ["mp4", "mov", "avi", "mpeg", "mpg", "m4v"]
        return videoExtensions.contains(where: name.lowercased().hasSuffix)
    }
    
    private func formatDuration(_ seconds: Int32) -> String {
        let totalSeconds = Int(seconds)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let secs = totalSeconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        } else {
            return String(format: "%d:%02d", minutes, secs)
        }
    }
}

struct StatusBadge: View {
    let status: FileStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(status.color)
            .cornerRadius(8)
    }
}

#Preview {
    let context = PersistenceController.shared.container.viewContext
    let file = File(context: context)
    file.name = "Myvideo.mp4"
    file.duration = 123
    file.status = "In progress"
    return FileRowView(file: file)
        .environmentObject(PageManager())
        .environment(\.managedObjectContext, context)
}

