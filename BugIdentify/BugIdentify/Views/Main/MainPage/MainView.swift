
import SwiftUI

struct MainView: View {
    @AppStorage("pw") private var pw: Bool = true
    @StateObject private var purch = PurchMan()
    @FocusState private var focus
    @State private var searchText: String = ""
    @State private var selection: Selection = .main
    @State private var selectedAction: Bool = false
    @State private var camNavlink: Bool = false
    @State private var galNavlink: Bool = false
    let search = ["Ladybug", "длоLadybug"]
    let descr = ["Coccinellidae", "Coccinellidae"]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                
                switch selection {
                case .main:
                    main
                        .padding(.horizontal)
                case .collection:
                    CollectionTab()
                }
                

                if !focus {
                    RoundedRectangle(cornerRadius: 100)
                        .frame(maxWidth: .infinity, maxHeight: 73)
                        .foregroundStyle(Color(red: 0.98, green: 0.99, blue: 0.97))
                        .overlay {
                            HStack {
                                VStack(spacing: 7) {
                                    Image(selection == .main ? "Home on": "Home off")
                                    Text("Home".translate())
                                        .font(.inter(size: 12, weight: .semibold))
                                        .foregroundStyle(selection == .main ? .black: Color(red: 0.75, green: 0.87, blue: 0.75))
                                }
                                .onTapGesture {
                                    withAnimation(.spring(duration: 0.2)) {
                                        selection = .main
                                    }
                                }
                                
                                Spacer()
                                
                                VStack(spacing: 7) {
                                    Image(selection == .collection ? "collection on": "collection off")
                                    Text("My Rocks")
                                        .font(.inter(size: 12, weight: .semibold))
                                        .foregroundStyle(selection == .collection ? .black: Color(red: 0.75, green: 0.87, blue: 0.75))
                                }
                                .onTapGesture {
                                    withAnimation(.spring(duration: 0.2)) {
                                        selection = .collection
                                    }
                                }
                                
                            }
                            .frame(width: .size.width/1.44, height: 46)
                        }
                        .overlay(alignment: .top) {



                            Button {
                                selectedAction = true
                            } label: {
                                Image("ScanButton")
                                    .offset(y: -30)
                            }
                        }
                        .padding(.horizontal)
                }
                
                NavigationLink(isActive: $camNavlink, destination: { Camera(isGal: false, result: nil, history: nil) }, label: {
                    EmptyView()
                })
                NavigationLink(isActive: $galNavlink, destination: { Camera(isGal: true, result: nil, history: nil) }, label: {
                    EmptyView()
                })
                
            }
            .multilineTextAlignment(.leading)
            .foregroundStyle(Color(red: 0.11, green: 0.11, blue: 0.11))
            .frame(maxWidth: .infinity, maxHeight: .infinity)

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
            .onTapGesture {
                searchText = ""
                withAnimation(.easeInOut(duration: 0.2)) {
                    focus = false
                }
            }
            .confirmationDialog("Select source", isPresented: $selectedAction, titleVisibility: .visible) {
                Button("Camera") {
                    camNavlink = true
                }.tint(.red)
                Button("Gallery") {
                   galNavlink = true
                }
               
            }
        }
        
    }
    
    var main: some View {
        VStack(spacing: 0) {
            

            HStack(spacing: 0) {
                Text("Bug Identify")
                    .font(.geologica(size: 19.48776))
                    .fontWeight(.bold)
                    .frame(width: focus ? 0: .infinity, height: focus ? 0: .infinity)
                    .animation(.spring(duration: 0.2), value: focus)
                
                Spacer()
                
                TextField("search bug", text: $searchText)
                    .font(.geologica(size: 14.51643))
                    .foregroundStyle(.black)
                    .frame(maxWidth: focus ? .infinity: .size.width/2.45)
                    .overlay(alignment: .trailing, content: {
                        Image("glass")
                    })
                    .padding(.horizontal, 15)
                    .padding(.vertical, 11)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .focused($focus)
                    .animation(.spring(duration: 0.2), value: focus)
                
            }
            .padding(.bottom, 5)
            

            if searchText == "" {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {

                        RoundedRectangle(cornerRadius: 26)
                            .foregroundStyle(Color(red: 0.98, green: 0.99, blue: 0.97))
                            .frame(height: 250)
                            .frame(maxWidth: .infinity)
                            .overlay {
                                    



                                Button {
                                    selectedAction = true
                                } label: {
                                    GeometryReader { geometry in
                                        Image("butterfly")
                                            .position(x: geometry.frame(in: .local).midX, y: geometry.frame(in: .local).minY)
                                        VStack(spacing: 0) {
                                            Text("Find the any insects".translate())
                                                .font(.geologica(size: 21.4984))
                                                .fontWeight(.bold)
                                                .padding(.bottom, 4.02)
                                            Text("Discover another world for yourself".translate())
                                                .font(.geologica(size: 14.33227))
                                                .fontWeight(.light)
                                                .opacity(0.62)
                                                .padding(.bottom, 16.98)
                                            
                                            Text("Find a bug".translate())
                                                .font(.geologica(size: 14.33227))
                                                .fontWeight(.semibold)
                                                .foregroundStyle(.white)
                                                .frame(width: geometry.frame(in: .local).width/1.52, height: 50)
                                                .background(Color(red: 0.16, green: 0.82, blue: 0.18))
                                                .clipShape(Capsule())
                                            
                                        }
                                        .position(x: geometry.frame(in: .local).midX, y: geometry.frame(in: .local).midY+40)
                                    }
                                }
                            }
                            .padding(.top, 75)
                        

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
                        

                        NavigationLink {
                            AIChat()
                                .navigationBarBackButtonHidden()
                        } label: {
                            RoundedRectangle(cornerRadius: 19)
                                .frame(height: 167)
                                .frame(maxWidth: .infinity)
                                .foregroundStyle(Color(red: 0.98, green: 0.99, blue: 0.97))
                                .overlay {
                                    GeometryReader { geometry in
                                        let geo = geometry.frame(in: .local)
                                        VStack(alignment: .leading, spacing: 0) {
                                            Text("AI Professor".translate())
                                                .font(.geologica(size: 21.4984))
                                                .fontWeight(.bold)
                                                .padding(.bottom, 5.03)
                                            
                                            Text("he can help you find any stone".translate())
                                                .font(.geologica(size: 14.33227))
                                                .opacity(0.62)
                                                .padding(.bottom, 21.97)
                                            
                                            Text("Start chat")
                                                .font(.geologica(size: 14.33227))
                                                .fontWeight(.semibold)
                                                .foregroundStyle(.white)
                                                .frame(width: 160, height: 50)
                                                .background(Color(red: 0.16, green: 0.82, blue: 0.18))
                                                .clipShape(Capsule())
                                        }
                                        .frame(width: 220)
                                        .position(x: geo.minX+138, y: geo.midY)
                                        
                                    }
                                }
                                .overlay(alignment: .trailing) {
                                    Image("godbless")
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 19))
                                .padding(.bottom, 18)
                        }
                        

                        Text("Popular Scans".translate())
                            .font(.geologica(size: 18))
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 9)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(0..<3) { _ in
                                    VStack(spacing: 10) {
                                        RoundedRectangle(cornerRadius: 26)
                                            .frame(width: 127, height: 127)
                                            .foregroundStyle(.white)
                                        
                                        Text("Bug")
                                            .font(.geologica(size: 14.33227))
                                            .opacity(0.62)
                                    }
                                }
                            }
                        }
                        

                        Text("Articles".translate())
                            .font(.geologica(size: 18))
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 9)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(0..<3) { _ in
                                    RoundedRectangle(cornerRadius: 19)
                                        .frame(width: 317, height: 177)
                                        .foregroundStyle(.white)
                                }
                            }
                        }
                        
                    }
                }
                .padding(.bottom, 33)
            } else {
                ScrollView {
                    VStack {
                        ForEach(0..<search.count, id: \.self) { index in
                            if search[index].uppercased().hasPrefix(searchText.uppercased()) {
                                RoundedRectangle(cornerRadius: 26)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 80)
                                    .foregroundStyle(Color(red: 0.98, green: 0.99, blue: 0.97))
                                    .overlay {
                                        HStack(spacing: 21) {
                                            Image("bugsearch")
                                                .frame(width: 59, height: 59)
                                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                                .padding(.leading, 10)
                                            
                                            VStack(alignment: .leading, spacing: 3.4) {
                                                HStack(spacing: 0) {
                                                    Text(searchText.firstUp())
                                                        .font(.geologica(size: 19.73327))
                                                        .fontWeight(.semibold)
                                                        .foregroundStyle(Color(red: 0.16, green: 0.82, blue: 0.18))
                                                    
                                                    Text(search[index].firstUp().replacingOccurrences(of: searchText.firstUp(), with: ""))
                                                        .font(.geologica(size: 19.73327))
                                                        .fontWeight(.semibold)

                                                }
                                                Text(descr[index])
                                                    .font(.geologica(size: 13.15552))
                                                    .fontWeight(.light)
                                                    .opacity(0.62)
                                            }
                                            
                                            Spacer()
                                            
                                            Image("arrowRight")
                                                .padding(.trailing, 21)
                                        }
                                    }
                            }
                        }
                    }
                    .padding(.top, 21)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                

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
        }}
    
}

#Preview {
    MainView()
}

extension MainView {
    enum Selection {
        case main
        case collection
    }
    
}
