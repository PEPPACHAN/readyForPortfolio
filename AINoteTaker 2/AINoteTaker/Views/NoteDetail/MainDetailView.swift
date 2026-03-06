






import SwiftUI

struct MainDetailView: View {
    private let languagesArray = ["en", "ru", "de", "it", "es", "fr"]
    

    @State private var selectedLanguage: String = "en"
    @AppStorage("language") private var language = "en"
    
    @State private var translateShow = false
    @State private var appColorAccent = LinearGradient(
        stops: [
            Gradient.Stop(color: Color(red: 0.53, green: 0.53, blue: 1), location: 0.00),
            Gradient.Stop(color: Color(red: 0.44, green: 0.44, blue: 0.96), location: 0.25),
            Gradient.Stop(color: Color(red: 0.35, green: 0.35, blue: 0.92), location: 0.50),
            Gradient.Stop(color: Color(red: 0.26, green: 0.26, blue: 0.88), location: 0.75),
            Gradient.Stop(color: Color(red: 0.17, green: 0.17, blue: 0.85), location: 1.00),
        ],
        startPoint: UnitPoint(x: 0, y: 0.5),
        endPoint: UnitPoint(x: 1, y: 0.5)
    )
    
    @Binding var date: String
    @Binding var time: String
    @Binding var note: Notes
    
    var body: some View {
        NavigationView {
            ZStack{
                VStack {

                    Text("Hello, World!")
                    buttons()
                    
                    fullTranscriptButton()
                }
                
                if translateShow {
                    ZStack {
                        Rectangle()
                            .foregroundStyle(Color.black.opacity(0.6))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .ignoresSafeArea(.all)
                            .onTapGesture {
                                translateShow = false
                            }
                        

                        translateView()
                    }
                }
            }
        }
    }
}

extension MainDetailView {

    func buttons() -> some View {
        VStack {
            HStack(spacing: 5) {
                NavigationLink {

                } label: {
                    HStack {
                        Image("card")
                        Text("Card".changeLocale(lang: language))
                    }
                    .frame(height: 44)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 20)
                    .padding(.vertical, 5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .inset(by: 0.5)
                            .stroke(Color(red: 0.53, green: 0.53, blue: 1), lineWidth: 1)
                        
                    )
                }
                
                NavigationLink {

                } label: {
                    HStack {
                        Image("device-message")
                        Text("Test".changeLocale(lang: language))
                    }
                    .frame(height: 44)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 20)
                    .padding(.vertical, 5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .inset(by: 0.5)
                            .stroke(Color(red: 0.53, green: 0.53, blue: 1), lineWidth: 1)
                        
                    )
                }
            }
            

            
            NavigationLink {

            } label: {
                HStack {
                    Image("edit")
                    Text("EditNote".changeLocale(lang: language))
                }
                .frame(height: 44)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 20)
                .padding(.vertical, 5)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .inset(by: 0.5)
                        .stroke(Color(red: 0.53, green: 0.53, blue: 1), lineWidth: 1)
                    
                )
            }
            NavigationLink {

            } label: {
                HStack {
                    Image("share")
                    Text("Share".changeLocale(lang: language))
                }
                .frame(height: 44)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 20)
                .padding(.vertical, 5)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .inset(by: 0.5)
                        .stroke(Color(red: 0.53, green: 0.53, blue: 1), lineWidth: 1)
                    
                )
            }
            
            Button {
                translateShow = true
            } label: {
                HStack {
                    Image("translate")
                    Text("Translate".changeLocale(lang: language))
                }
                .frame(height: 44)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 20)
                .padding(.vertical, 5)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .inset(by: 0.5)
                        .stroke(Color(red: 0.53, green: 0.53, blue: 1), lineWidth: 1)
                    
                )
            }
            
            NavigationLink {

            } label: {
                HStack {
                    Image("folder-2")
                    Text("AddToFolder".changeLocale(lang: language))
                }
                .frame(height: 44)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 20)
                .padding(.vertical, 5)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .inset(by: 0.5)
                        .stroke(Color(red: 0.53, green: 0.53, blue: 1), lineWidth: 1)
                    
                )
            }
            HStack {
                Image("trash")
                Text("Delete".changeLocale(lang: language))
                    .foregroundStyle(
                        LinearGradient(
                            stops: [
                                Gradient.Stop(color: Color(red: 0.97, green: 0.5, blue: 0.5), location: 0.00),
                                Gradient.Stop(color: Color(red: 0.95, green: 0.4, blue: 0.41), location: 0.25),
                                Gradient.Stop(color: Color(red: 0.92, green: 0.31, blue: 0.33), location: 0.50),
                                Gradient.Stop(color: Color(red: 0.9, green: 0.22, blue: 0.24), location: 0.75),
                                Gradient.Stop(color: Color(red: 0.88, green: 0.13, blue: 0.15), location: 1.00),
                            ],
                            startPoint: UnitPoint(x: 0, y: 0.5),
                            endPoint: UnitPoint(x: 1, y: 0.5)
                        )
                    )
            }
            .frame(height: 44)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 20)
            .padding(.vertical, 5)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .inset(by: 0.5)
                    .stroke(Color(red: 0.97, green: 0.5, blue: 0.5), lineWidth: 1)
                
            )
        }
        .font(.system(size: 16, weight: .semibold))
        .padding(.horizontal, 15)
    }
    

    func fullTranscriptButton() -> some View {
        HStack {
            Image("message-text")
            Text("FullTranscript".changeLocale(lang: language))
        }
        .frame(height: 44)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 20)
        .padding(.vertical, 5)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .inset(by: 0.5)
                .stroke(Color(red: 0.53, green: 0.53, blue: 1), lineWidth: 1)
            
        )
        .font(.system(size: 16, weight: .semibold))
        .padding(.horizontal, 15)
    }
    

    func translateView() -> some View {
        VStack {
            VStack(spacing: 5) {
                HStack {
                    Text("Translate".changeLocale(lang: language))
                        .font(.system(size: 16, weight: .semibold))
                    Spacer()
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .onTapGesture {
                            translateShow = false
                        }
                }
                .foregroundStyle(Color.black)
                .padding(.bottom, 19)
                
                ForEach(languagesArray, id: \.self){ item in
                    HStack {
                        Text(
                            item == "en" ? "English":
                                item == "ru" ? "Russian":
                                item == "de" ? "German":
                                item == "it" ? "Italian":
                                item == "es" ? "Spanish":
                                item == "fr" ? "French":
                                ""
                        )
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
                        Spacer()
                        Image(systemName: selectedLanguage == item ? "checkmark.circle.fill": "circle")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(selectedLanguage != item ? Color(red: 0.5, green: 0.5, blue: 0.52): Color.white, appColorAccent)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .padding(.horizontal, 10)
                    .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                    .cornerRadius(10)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.1)) {
                            selectedLanguage = item
                        }
                        
                        
                    }
                }
            }
            .padding(10)
            .background(Color.white)
            .cornerRadius(10)
            
            HStack {
                Button {
                    translateShow = false
                } label: {
                    Text("Cancel".changeLocale(lang: language))
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.52))
                        .padding(.vertical, 10)
                        .background(Color(red: 0.93, green: 0.93, blue: 0.94))
                        .cornerRadius(10)
                }
                
                Button {

                    translateShow = false
                } label: {
                    Text("Ok".changeLocale(lang: language))
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .foregroundColor(Color.white)
                        .padding(.vertical, 10)
                        .background(appColorAccent)
                        .cornerRadius(10)
                }
            }
        }
        .padding(.horizontal, 15)
    }
}




