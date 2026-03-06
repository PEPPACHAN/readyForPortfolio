
import SwiftUI

struct Settings: View {
    @AppStorage("pw") private var pw: Bool = true
    @StateObject private var purch = PurchMan()
    @Environment(\.presentationMode) private var pres
    @AppStorage("save to galary") private var isSaving: Bool = false
    let langs = ["en", "de", "it", "es", "fr"]
    @State private var isLang = false
    @State private var selectedLang: String = .lg
    
    var body: some View {
        VStack(spacing: 0) {
            Text("Settings".translate())
                .font(.geologica(size: 19.48776, weight: .bold))
                .frame(maxWidth: .infinity)
                .overlay(alignment: .leading) {
                    Button {
                        pres.wrappedValue.dismiss()
                    } label: {
                        Image("arrowRight")
                            .rotationEffect(Angle(degrees: 180))
                            .frame(width: 39.62268, height: 39.62268)
                            .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                            .clipShape(Circle())
                    }

                }
                .padding(.bottom, 27.38)
            
            ScrollView(showsIndicators: false) {
                Text("General".translate())
                    .font(.geologica(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 17)
                
                HStack(spacing: 0) {
                    Text("Language".translate())
                        .font(.geologica(size: 16, weight: .semibold))
                        .padding(.trailing, 8)
                    Text(String.lg.uppercased())
                        .font(.geologica(size: 12.12251, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 46, height: 24)
                        .background(Color(red: 0.19, green: 0.84, blue: 0.25))
                        .clipShape(Capsule())
                    
                    Spacer()
                    
                    Image("arrowRight")
                        .opacity(0.3)

                }
                .frame(height: 55)
                .padding(.leading, 30)
                .padding(.trailing, 11.4)
                .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                .clipShape(Capsule())
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isLang = true
                    }
                }
                
                HStack(spacing: 0) {
                    Toggle("Save to Gallery".translate(), isOn: $isSaving)
                        .font(.geologica(size: 16, weight: .semibold))
                        .padding(.trailing, 8)
                        .tint(Color(red: 0.2, green: 0.78, blue: 0.35))

                }
                .frame(height: 55)
                .padding(.leading, 30)
                .padding(.trailing, 11.4)
                .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                .clipShape(Capsule())
                .padding(.bottom, 25)
                
                Text("Other".translate())
                    .font(.geologica(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 17)
                
                Text("Privacy Policy".translate())
                    .font(.geologica(size: 16, weight: .semibold))
                    .frame(height: 55)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 30)
                    .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                    .clipShape(Capsule())
                    .padding(.bottom, 9)
                    .onTapGesture {
                        if let url = URL(string: "") {
                           UIApplication.shared.open(url)
                        }
                    }
                
                Text("Terms of Use".translate())
                    .font(.geologica(size: 16, weight: .semibold))
                    .frame(height: 55)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 30)
                    .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                    .clipShape(Capsule())
                    .padding(.bottom, 9)
                    .onTapGesture {
                        if let url = URL(string: "") {
                           UIApplication.shared.open(url)
                        }
                    }
                
                Text("Contact Us".translate())
                    .font(.geologica(size: 16, weight: .semibold))
                    .frame(height: 55)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 30)
                    .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                    .clipShape(Capsule())
                    .padding(.bottom, 9)
                
            }
            

            if purch.hasPro {
                RoundedRectangle(cornerRadius: 19)
                    .frame(height: 100)
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(Color(red: 0.98, green: 0.99, blue: 0.97))
                    .overlay {
                        GeometryReader { geometry in
                            VStack(alignment: .leading, spacing: 4.4) {
                                HStack(spacing: 3) {
                                    Text("Upgrade plan".translate())
                                        .font(.geologica(size: 19.73327))
                                        .fontWeight(.bold)
                                    
                                    Text("1")
                                        .font(.inter(size: 13.36303))
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                        .frame(width: 23, height: 23)
                                        .background(Color(red: 0.16, green: 0.82, blue: 0.18))
                                        .clipShape(Circle())
                                    
                                }
                                
                                Text("to unlock all app functions".translate())
                                    .font(.geologica(size: 13.15552))
                                    .fontWeight(.medium)
                                    .opacity(0.62)
                            }
                            .frame(width: 200, alignment: .leading)
                            .position(x: geometry.frame(in: .local).minX+128, y: geometry.frame(in: .local).midY)
                            
                            Image("cow")
                                .position(x: geometry.frame(in: .local).maxX-85, y: geometry.frame(in: .local).midY)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 19))
                    .onTapGesture {
                        pw = true
                    }
            }
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 15)
        .overlay {
            if isLang {
                ZStack {
                    Color.black.opacity(0.37)
                        .ignoresSafeArea()
                        .onTapGesture {
                            isLang = false
                            selectedLang = .lg
                        }
                    
                    RoundedRectangle(cornerRadius: 26)
                        .frame(width: .size.width/1.26, height: 406)
                        .foregroundStyle(.white)
                        .overlay {
                            GeometryReader { geometry in
                                let geo = geometry.frame(in: .local)
                                VStack(spacing: 22) {
                                    Text("Select Language".translate())
                                        .font(.geologica(size: 20.81703, weight: .semibold))
                                        .frame(width: geo.width)
                                        .overlay(alignment: .topTrailing) {
                                            Image(systemName: "xmark")
                                                .font(.geologica(size: 16, weight: .semibold))
                                                .foregroundStyle(Color(red: 0.65, green: 0.65, blue: 0.65))
                                                .padding(.trailing, 14.18)
                                                .onTapGesture {
                                                    isLang = false
                                                    selectedLang = .lg
                                                }
                                        }
                                        .padding(.top, 22)
                                        .padding(.bottom, 5)
                                    
                                    ForEach(langs, id: \.self) { item in
                                        HStack {
                                            lang(item)
                                                .font(.geologica(size: 16.51312))
                                                .foregroundStyle(.black)
                                            
                                            Spacer()
                                            
                                            Image(selectedLang == item ? "check": "circle")
                                                .resizable()
                                                .frame(width: 28.81519, height: 28.81519)
                                        }
                                        .padding(.horizontal, 18)
                                        .onTapGesture {
                                            withAnimation(.spring(duration: 0.2)) {
                                                selectedLang = item
                                            }
                                        }
                                    }
                                    
                                    Button {
                                        String.changeLG(lang: selectedLang)
                                        isLang = false
                                    } label: {
                                        Text("Choose language".translate())
                                            .font(.geologica(size: 14.33, weight: .semibold))
                                            .foregroundStyle(.white)
                                            .frame(width: geo.width-40, height: 50)
                                            .background(Color(red: 0.19, green: 0.84, blue: 0.25))
                                            .clipShape(Capsule())
                                        
                                    }

                                }
                            }
                        }
                }
            }
        }
        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
        .background(
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 0.91, green: 1, blue: 0.65), location: 0.00),
                    Gradient.Stop(color: Color(red: 0.88, green: 0.96, blue: 0.81), location: 0.59),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
        )
    }
}

#Preview {
    MainView()
}

extension Settings {
    func lang(_ lang: String) -> some View {
        switch lang {
        case "en":
            Text("English")
        case "de":
            Text("German")
        case "it":
            Text("Italian")
        case "es":
            Text("Spanish")
        case "fr":
            Text("French")
        default:
            Text("English")
            
            
        }
    }
}
