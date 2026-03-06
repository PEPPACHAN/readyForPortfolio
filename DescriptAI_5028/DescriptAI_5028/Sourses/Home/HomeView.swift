






import SwiftUI
import CoreData

struct HomeView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var pageManager: PageManager
    
    @StateObject private var vm = MainViewModel()
    @StateObject private var filterVM = FilterViewModel()
    @FocusState private var isSearch
    @State private var showFilter = false
    @State private var selectedFileForAction: File?
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \File.timestamp, ascending: false)],
        animation: .default
    ) private var allFiles: FetchedResults<File>
    

    private var files: [File] {
        var filtered = Array(allFiles)
        

        let allowedStatuses: [String]
        switch vm.selectedMode {
        case .transcribe:
            allowedStatuses = ["In progress", "Transcribed", "Completed", "Error"]
        case .enhance:
            allowedStatuses = ["In progress", "Enhanced", "Completed", "Error"]
        }
        
        filtered = filtered.filter { file in
            guard let status = file.status else { return false }
            return allowedStatuses.contains(status)
        }
        

        if filterVM.selectedStatus != .all {
            let statusString: String
            switch filterVM.selectedStatus {
            case .all:
                statusString = ""
            case .enhanced:
                statusString = "Enhanced"
            case .transcribed:
                statusString = "Transcribed"
            case .inProgress:
                statusString = "In progress"
            }
            
            filtered = filtered.filter { file in
                file.status == statusString
            }
        }
        

        if filterVM.selectedDuration != .all {
            filtered = filtered.filter { file in
                let duration = Int(file.duration)
                guard duration > 0 else { return false }
                let durationInMinutes = duration / 60
                
                switch filterVM.selectedDuration {
                case .all:
                    return true
                case .zeroToFive:
                    return durationInMinutes >= 0 && durationInMinutes <= 5
                case .fiveToTen:
                    return durationInMinutes > 5 && durationInMinutes <= 10
                case .tenToThirty:
                    return durationInMinutes > 10 && durationInMinutes <= 30
                }
            }
        }
        

        filtered.sort { file1, file2 in
            let timestamp1 = file1.timestamp ?? Date.distantPast
            let timestamp2 = file2.timestamp ?? Date.distantPast
            
            switch filterVM.selectedSort {
            case .newestFirst:
                return timestamp1 > timestamp2
            case .oldestFirst:
                return timestamp1 < timestamp2
            }
        }
        
        return filtered
    }
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                Text("Descript")
                    .font(.helvNeu(size: 32))
                    .foregroundColor(.black)
                    .padding(.bottom, 12)
                
                HStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Image(.search)
                            .foregroundColor(.gray)
                            .font(.system(size: 16))
                        
                        TextField("Search projects...", text: $vm.searchText)
                            .font(.system(size: 15))
                            .focused($isSearch)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.circleBG)
                    )
                    
                    Button {
                        showFilter = true
                    } label: {
                        Image(.filter)
                            .foregroundColor(.black)
                            .font(.system(size: 18))
                            .frame(width: 44, height: 52)
                            .background(Color.circleBG)
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 16)
            .background(
                Color.white
                    .clipShape(.rect(cornerRadii: RectangleCornerRadii(bottomLeading: 40, bottomTrailing: 40)))
                    .ignoresSafeArea()
                    .onTapGesture {
                        isSearch = false
                    }
            )
            .padding(.bottom, 4)
            
            VStack(spacing: 0) {
                ZStack {
                    Color.black.clipShape(RoundedRectangle(cornerRadius: 20))
                        .frame(width: 168)
                        .frame(maxWidth: .infinity, alignment: vm.selectedMode == .transcribe ? .leading: .trailing)
                        .frame(height: 52)
                        .padding(4)
                    
                    HStack(spacing: 12) {
                        ActionButton(
                            title: "Transcribe",
                            icon: .subtitle,
                            isSelected: vm.selectedMode == .transcribe
                        ) {
                            vm.selectedMode = .transcribe
                        }
                        
                        ActionButton(
                            title: "Enhance",
                            icon: .magicpen,
                            isSelected: vm.selectedMode == .enhance
                        ) {
                            vm.selectedMode = .enhance
                        }
                    }
                }
                .background(Color.circleBG)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .padding(.horizontal)
                .padding(.top, 20)
                

                if files.isEmpty {

                    Spacer()
                        .frame(height: 120)
                    
                    VStack(spacing: 8) {
                        Text("Empty")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(.black)
                        
                        Text("Create a new clip or add a file first")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                    }
                } else {
                    List {
                        ForEach(files, id: \.objectID) { file in
                            FileRowView(file: file) {
                                selectedFileForAction = file
                            }
                            .listRowInsets(.init(top: 4, leading: 8, bottom: 4, trailing: 8))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button {
                                    deleteFile(file)
                                } label: {
                                    Image(.trashButton)
                                }
                                .tint(.clear)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .padding(.top, 12)
                    .padding(.bottom, 40)
                }
                
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .background(
                Color.white
                    .clipShape(RoundedRectangle(cornerRadius: 40))
                    .ignoresSafeArea()
                    .onTapGesture {
                        isSearch = false
                    }
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.circleBG.onTapGesture {
            isSearch = false
        })
        .animation(.spring(duration: 0.2), value: vm.selectedMode)
        .sheet(isPresented: $showFilter) {
            FilterView(filterVM: filterVM)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(40)
                .presentationDetents([.height(652)])
        }
        .sheet(item: $selectedFileForAction) { file in
            ActionSelectionView(file: file)
                .onDisappear {

                    selectedFileForAction = nil
                }
        }
    }
    
    private func deleteFile(_ file: File) {

        if let filePath = file.file, FileManager.default.fileExists(atPath: filePath) {
            do {
                try FileManager.default.removeItem(atPath: filePath)
                print("File deleted from cache: \(filePath)")
            } catch {
                print("Error deleting file from cache: \(error.localizedDescription)")
            }
        }
        
        withAnimation {
            viewContext.delete(file)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting file: \(error.localizedDescription)")
            }
        }
    }
}


struct ActionButton: View {
    let title: String
    let icon: ImageResource
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .frame(width: 20, height: 20)
                .mask({
                    Image(icon)
                })
                .foregroundStyle(isSelected ? .white: .black)
            
            Text(title)
                .font(.system(size: 16, weight: .medium))
        }
        .onTapGesture(perform: action)
        .foregroundColor(isSelected ? .white : .black)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
    }
}




