






import SwiftUI
import CoreData

struct EditTextView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject private var pageManager: PageManager
    @State private var editedTexts: [Transcript: String] = [:]
    @FocusState private var focusedField: Transcript?
    
    var body: some View {
        VStack(spacing: 0) {

            HStack {
                Button {
                    pageManager.selectedPage = .transcription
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
                
                Text("Edit text")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)
                
                Spacer()
                

                Color.clear
                    .frame(width: 44, height: 52)
                    .padding()
            }
            .background(Color.white)
            

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(pageManager.selectedTranscripts, id: \.objectID) { transcript in
                        VStack(alignment: .leading, spacing: 8) {

                            if let timecode = transcript.timecode {
                                Text(timecode)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.gray)
                            }
                            

                            TextEditor(text: Binding(
                                get: {
                                    editedTexts[transcript] ?? transcript.text ?? ""
                                },
                                set: { newValue in
                                    editedTexts[transcript] = newValue
                                }
                            ))
                            .font(.system(size: 16))
                            .foregroundColor(.black)
                            .frame(minHeight: 100)
                            .padding(12)
                            .background(Color.gray.opacity(0.05))
                            .cornerRadius(12)
                            .focused($focusedField, equals: transcript)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
            }
            

            Button {
                saveChanges()
            } label: {
                Text("Save")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.black)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
            .background(Color.white)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .onAppear {

            for transcript in pageManager.selectedTranscripts {
                editedTexts[transcript] = transcript.text
            }
        }
    }
    
    private func saveChanges() {
        guard let file = pageManager.selectedFile else { return }
        

        for (transcript, newText) in editedTexts {
            if let existingTranscript = try? viewContext.existingObject(with: transcript.objectID) as? Transcript {
                existingTranscript.text = newText.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        

        if let allTranscripts = file.trans as? Set<Transcript> {
            let sortedTranscripts = allTranscripts.sorted { transcript1, transcript2 in
                let timecode1 = transcript1.timecode ?? ""
                let timecode2 = transcript2.timecode ?? ""
                return timecode1 < timecode2
            }
            
            let fullText = sortedTranscripts
                .compactMap { $0.text?.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .joined(separator: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            
            file.transcript = fullText
        }
        

        do {
            try viewContext.save()
            print("✅ Changes saved successfully")
            

            pageManager.selectedTranscripts = []
            

            pageManager.selectedPage = .transcription
        } catch {
            print("❌ Error saving changes: \(error.localizedDescription)")
        }
    }
}

