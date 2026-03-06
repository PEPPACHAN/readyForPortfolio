






import SwiftUI

struct Home: View {
    
    @AppStorage("language") private var language = "en"
    @State private var isFav = false
    @State private var sorting: Sorting = .plants
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                
                    HStack {
                        Text("Plant Up".changeLocale(lang: language))
                            .font(.custom("Geologica", size: 18))
                            .fontWeight(.bold)
                            .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                            .frame(maxWidth: .infinity)
                            .overlay(alignment: .trailing) {
                                NavigationLink {
                                    Settings()
                                } label: {
                                    Image("settings")
                                }

                            }
                    }
                    .padding(.bottom, 16)
                    .padding(.horizontal, 17)
                
                ScrollView {
                    NavigationLink {
                        Paywall()
                            .offset(y: 33)
                    } label: {
                        Image("PaywallPlate")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxWidth: .infinity)
                            .overlay(alignment: .topTrailing) {
                                VStack(alignment: .leading, spacing: 0) {
                                    Text("Unlimited Access".changeLocale(lang: language))
                                        .font(.custom("Geologica", size: 18))
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                        .padding(.top, 18)
                                        .padding(.trailing, 12)
                                        .padding(.bottom, 6)
                                    
                                    HStack(spacing: 7) {
                                        Image("scan")
                                        Text("Any identify")
                                            .font(.custom("Geologica", size: 12))
                                            .foregroundStyle(
                                                Color(red: 234/255, green: 247/255, blue: 234/255)
                                            )
                                    }
                                    .padding(.bottom, 4)
                                    .padding(.leading, 9)
                                    
                                    HStack(spacing: 7) {
                                        Image("grow")
                                        Text("Care about your plants")
                                            .font(.custom("Geologica", size: 12))
                                            .foregroundStyle(
                                                Color(red: 234/255, green: 247/255, blue: 234/255)
                                            )
                                            .multilineTextAlignment(.leading)
                                    }
                                    .padding(.leading, 17)
                                    
                                }
                            }
                            .padding(.horizontal)
                    }
                    
                    HStack(spacing: 5) {
                        Text("Popular")
                            .font(.custom("Geologica", size: 18))
                            .fontWeight(.bold)
                            .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                        
                        Text("plants")
                            .font(.custom("Geologica", size: 18))
                            .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                        
                        Spacer()
                    }
                    .padding(.leading)
                    .padding(.top, 24)
                    .padding(.bottom, 12)
                    
                    ScrollView(.horizontal) {
                        HStack {
                            ForEach(1..<4) { index in
                                Image("pop\(index)")
                                    .overlay(alignment: .bottomLeading) {
                                        VStack(alignment: .leading) {
                                            Text("Ravenala")
                                                .font(.custom("Geologica", size: 16))
                                                .fontWeight(.medium)
                                                .foregroundStyle(.white)
                                            Text("Strelitziaceae")
                                                .font(.custom("Geologica", size: 12))
                                                .fontWeight(.medium)
                                                .foregroundStyle(.white.opacity(0.8))
                                        }
                                        .padding(.horizontal, 20)
                                        .padding(.bottom, 25)
                                    }
                                    .overlay(alignment: .topTrailing) {
                                        Image(isFav ? "heartFill": "heart")
                                            .padding(10)
                                            .onTapGesture {
                                                withAnimation(.spring(duration: 0.2)) {
                                                    isFav.toggle()
                                                }
                                            }
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 24)
                    
                    HStack(alignment: .center, spacing: 40) {
                        Spacer()
                        
                        Text("All Plants")
                            .font(.custom("Geologica", size: 18))
                            .fontWeight(sorting == .plants ? .bold: .regular)
                            .foregroundStyle( sorting == .plants ?
                                              Color(red: 56/255, green: 147/255, blue: 83/255):
                                                Color(red: 178/255, green: 178/255, blue: 178/255)
                            )
                            .overlay(alignment: .bottom) {
                                Circle()
                                    .frame(width: 6, height: 6)
                                    .foregroundStyle( sorting == .plants ?
                                                      Color(red: 56/255, green: 147/255, blue: 83/255): Color.clear
                                    )
                                    .offset(y: 5)
                            }
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    sorting = .plants
                                }
                            }
                        
                        Spacer()
                        
                        Text("Favorite")
                            .font(.custom("Geologica", size: 18))
                            .fontWeight(sorting == .favorites ? .bold: .regular)
                            .foregroundStyle( sorting == .favorites ?
                                              Color(red: 56/255, green: 147/255, blue: 83/255):
                                                Color(red: 178/255, green: 178/255, blue: 178/255)
                            )
                            .overlay(alignment: .bottom) {
                                Circle()
                                    .frame(width: 6, height: 6)
                                    .foregroundStyle( sorting == .favorites ?
                                                      Color(red: 56/255, green: 147/255, blue: 83/255): Color.clear
                                    )
                                    .offset(y: 5)
                            }
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    sorting = .favorites
                                }
                            }
                        
                        Spacer()
                    }
                    .padding(.bottom, 12)
                    
                    VStack {
                        ForEach(Array(stride(from: 1, to: 39, by: 2)), id: \.self) { index in
                            HStack(spacing: 0) {

                                NavigationLink {
                                    PlantDetail()
                                } label: {
                                    VStack(alignment: .leading, spacing: 0) {
                                        Image("\(index)")
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: screen.width/2.3)
                                            .cornerRadius(20)
                                            .padding(.bottom, 12)
                                        
                                        Text("Monstera")
                                            .font(.custom("Geologica", size: 18))
                                            .fontWeight(.medium)
                                            .foregroundStyle(
                                                Color(red: 32/255, green: 69/255, blue: 83/255)
                                            )
                                            .padding(.bottom, 6)
                                        
                                        Text("Genus: Araceae")
                                            .font(.custom("Geologica", size: 14))
                                            .fontWeight(.medium)
                                            .foregroundStyle(
                                                Color(red: 178/255, green: 178/255, blue: 178/255)
                                            )
                                            .padding(.bottom, 16)
                                        
                                    }
                                    .overlay(alignment: .topTrailing) {
                                        Image(isFav ? "heartFill": "heart")
                                            .padding(10)
                                            .onTapGesture {
                                                withAnimation(.spring(duration: 0.2)) {
                                                    isFav.toggle()
                                                }
                                            }
                                    }
                                }
                                
                                Spacer()
                                

                                NavigationLink {
                                    PlantDetail()
                                } label: {
                                    VStack(alignment: .leading, spacing: 0) {
                                        Image("\(index+1)")
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: screen.width/2.3)
                                            .cornerRadius(20)
                                            .padding(.bottom, 12)
                                        
                                        Text("Monstera")
                                            .font(.custom("Geologica", size: 18))
                                            .fontWeight(.medium)
                                            .foregroundStyle(
                                                Color(red: 32/255, green: 69/255, blue: 83/255)
                                            )
                                            .padding(.bottom, 6)
                                        
                                        Text("Genus: Araceae")
                                            .font(.custom("Geologica", size: 14))
                                            .fontWeight(.medium)
                                            .foregroundStyle(
                                                Color(red: 178/255, green: 178/255, blue: 178/255)
                                            )
                                            .padding(.bottom, 16)
                                        
                                    }
                                    .overlay(alignment: .topTrailing) {
                                        Image(isFav ? "heartFill": "heart")
                                            .padding(10)
                                            .onTapGesture {
                                                withAnimation(.spring(duration: 0.2)) {
                                                    isFav.toggle()
                                                }
                                            }
                                    }
                                }
                                
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, index+1 == 38 ? 100: 0)
                        }
                    }
                }
            }
            
        }
    }
}

extension Home {
    
    enum Sorting {
        case plants
        case favorites
    }
    
}

#Preview {
    Home()
}
