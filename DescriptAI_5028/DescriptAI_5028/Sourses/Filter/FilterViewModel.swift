






import Foundation

final class FilterViewModel: ObservableObject {
    @Published var selectedStatus: Status = .all
    @Published var selectedDuration: Duration = .all
    @Published var selectedSort: SortBy = .newestFirst
    
    enum Status: CaseIterable {
        case all
        case enhanced
        case transcribed
        case inProgress
    }
    
    enum Duration: CaseIterable {
        case all
        case zeroToFive
        case fiveToTen
        case tenToThirty
    }
    
    enum SortBy: CaseIterable {
        case newestFirst
        case oldestFirst
    }
    
    func resetFilters() {
        selectedStatus = .all
        selectedDuration = .all
        selectedSort = .newestFirst
    }
    
    func applyFilters() {

        print("Applied filters: Status: \(selectedStatus), Duration: \(selectedDuration), Sort: \(selectedSort)")
    }
}

