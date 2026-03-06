






import SwiftUI

struct Diagnose: View {
    
    @AppStorage("language") private var language = "en"
    private let names = ["Dark leaves", "Powdery mildew", "Gray mold", "Root rot", "Anthracnose", "Blackleg"]
    
    var body: some View {
        
        NavigationView {
            VStack {
                
                Text("Diagnose".changeLocale(lang: language))
                    .font(.custom("Geologica", size: 18))
                    .fontWeight(.bold)
                    .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                    .padding(.bottom, 16)
                
                ScrollView {
                    ForEach(Array(stride(from: 0, to: names.count, by: 2)), id: \.self) { index in
                        HStack {
                            NavigationLink {
                                DiagnoseDetail(diagnoseIndex: index)
                            } label: {
                                VStack(alignment: .leading, spacing: 12) {
                                    Image("diagnose\(index+1)")
                                    Text(names[index])
                                        .font(.custom("Geologica", size: 18))
                                        .fontWeight(.medium)
                                        .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                                }
                            }
                            
                            Spacer()
                            
                            NavigationLink {
                                DiagnoseDetail(diagnoseIndex: index+1)
                            } label: {
                                VStack(alignment: .leading, spacing: 12) {
                                    Image("diagnose\(index+2)")
                                    Text(names[index+1])
                                        .font(.custom("Geologica", size: 18))
                                        .fontWeight(.medium)
                                        .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                                }
                            }
                            
                        }
                        .padding(.horizontal, 17)
                        .padding(.bottom)
                        .padding(.bottom, index+2 == names.count ? 100: 0)
                        
                    }
                    
                }
                
            }
        }
        .background(Color.white)
    }
}

#Preview {
    Diagnose()
}
