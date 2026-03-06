






import SwiftUI

struct FilterView: View {
    @ObservedObject var filterVM: FilterViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 0) {

            HStack {
                Text("Filter")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.black)
                
                Spacer()
                
                Button("Reset") {
                    filterVM.resetFilters()
                }
                .font(.system(size: 16))
                .foregroundColor(.black.opacity(0.7))
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 24)
            
            ScrollView {
                VStack(spacing: 24) {

                    FilterSection(
                        title: "Status",
                        options: [
                            FilterOption(title: "All", isSelected: filterVM.selectedStatus == .all),
                            FilterOption(title: "Enhanced", isSelected: filterVM.selectedStatus == .enhanced),
                            FilterOption(title: "Transcribed", isSelected: filterVM.selectedStatus == .transcribed),
                            FilterOption(title: "In Progress", isSelected: filterVM.selectedStatus == .inProgress)
                        ],
                        onSelect: { index in
                            filterVM.selectedStatus = FilterViewModel.Status.allCases[index]
                        }
                    )
                    

                    FilterSection(
                        title: "Duration",
                        options: [
                            FilterOption(title: "All", isSelected: filterVM.selectedDuration == .all),
                            FilterOption(title: "0-5 mins", isSelected: filterVM.selectedDuration == .zeroToFive),
                            FilterOption(title: "5-10 mins", isSelected: filterVM.selectedDuration == .fiveToTen),
                            FilterOption(title: "10-30 mins", isSelected: filterVM.selectedDuration == .tenToThirty)
                        ],
                        onSelect: { index in
                            filterVM.selectedDuration = FilterViewModel.Duration.allCases[index]
                        }
                    )
                    

                    FilterSection(
                        title: "Sort by",
                        options: [
                            FilterOption(title: "Newest First", isSelected: filterVM.selectedSort == .newestFirst),
                            FilterOption(title: "Oldest First", isSelected: filterVM.selectedSort == .oldestFirst)
                        ],
                        onSelect: { index in
                            filterVM.selectedSort = FilterViewModel.SortBy.allCases[index]
                        }
                    )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            

            Button {
                filterVM.applyFilters()
                dismiss()
            } label: {
                Text("Apply")
                    .font(.helvNeu(size: 18))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.accentColor)
                    .cornerRadius(24)
            }
            .padding(.horizontal, 20)
        }
        .background(Color.white)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

struct FilterSection: View {
    let title: String
    let options: [FilterOption]
    let onSelect: (Int) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.black)
                .padding(.bottom, 12)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                    FilterOptionButton(
                        title: option.title,
                        isSelected: option.isSelected
                    ) {
                        onSelect(index)
                    }
                }
            }
        }
    }
}

struct FilterOption {
    let title: String
    let isSelected: Bool
}

struct FilterOptionButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                Spacer()
                
                ZStack {
                    Image(systemName: !isSelected ? "circle": "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(isSelected ? .accent: .black.opacity(0.6))
                }
            }
            .frame(height: 52)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
            )
            .animation(.spring(duration: 0.2), value: isSelected)
        }
    }
}

#Preview {
    FilterView(filterVM: FilterViewModel())
}

