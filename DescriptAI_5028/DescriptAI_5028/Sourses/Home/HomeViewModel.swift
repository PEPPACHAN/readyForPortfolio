






import Foundation
import SwiftUI
import CoreData

enum FileStatus: String {
    case inProgress = "In progress"
    case transcribed = "Transcribed"
    case enhanced = "Enhanced"
    case completed = "Completed"
    case error = "Error"
    
    var color: Color {
        switch self {
        case .inProgress:
            return Color.purple.opacity(0.7)
        case .transcribed, .enhanced:
            return Color.purple
        case .completed:
            return Color.green
        case .error:
            return Color.red
        }
    }
}

final class HomeViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var selectedMode: ActionMode = .transcribe
    
    var filteredFiles: [File] {

        return []
    }
}

