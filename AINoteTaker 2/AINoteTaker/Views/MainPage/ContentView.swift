






import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Notes.timestamp, ascending: true)],
        animation: .default)
    private var notes: FetchedResults<Notes>
    
    @AppStorage("isFirstAppear") private var isFirstAppear = true
    
    var body: some View {
        ZStack {
            if isFirstAppear {
                FeaturesPageView()
            } else {
                MainPageView()
            }
        }
        .onAppear {
            if isFirstAppear {
                createFirstNote()
            }
        }
            
    }
}

extension ContentView {
    func createFirstNote() {
        viewContext.performAndWait {
            let newItem = Notes(context: viewContext)
            newItem.folder = ""
            newItem.language = Locale.current.languageCode ?? "en"
            newItem.mediaPath = ""
            newItem.noteTitle = "Hello! Create your first note 📝"
            newItem.stringBody = "**Guide to AI Note Taker**\n\n##Summary:##\n• AI Note Taker is an advanced tool that transforms audio or video content into structured notes, flashcards, quizzes, and various other formats.\n• It is compatible with iPhone, iPad, Android (web), and desktop (web) platforms.\n\n##Inquiry: Is AI Note Taker Effective?##\n• Our ratings and feedback from students in our Discord community have shown that AI Note Taker has significantly contributed to helping numerous students excel in final exams, enhance their understanding of course materials, and overall improve their academic performance.\n• Many parents have purchased AI Note Taker for their children in school, aiming to enhance their academic performance.\n• Today, AI Note Taker is being utilized by young professionals for on-the-go recording of meetings and audio, providing instant AI-generated summaries.\n\n##Make a Note##\n#1. Use a YouTube Video Link#\nPaste the YouTube link.﻿﻿Auto-detect language option available; highly recommended, especially for English. You can also type \"summary.new/\" before any YouTube URL in your browser to create an instant summary for that video. A nice hack for AI Note Taker Unlimited Pass subscribers\n#2. Upload Audio#\nStart creating a new note and select \"Download audio\" in the menu, then select the recording language and choose the one you need from the files.\n#3. Record Audio#\nStart creating a new note and select \"Upload audio\" from the menu, then select the recording language and start recording."
            newItem.timestamp = Date()
            
            do {
                try viewContext.save()
            } catch {
                print(error.localizedDescription)
            }
            
        }
    }
}
































































#Preview {
    ContentView()
}
