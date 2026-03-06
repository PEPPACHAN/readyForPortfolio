






import SwiftUI

struct PlantDetail: View {
    
    @Environment(\.presentationMode) private var presentationMode
    @AppStorage("language") private var language = "en"
    @AppStorage("showBottomBar") private var showBar = true
    @State private var isFav = false
    private let screen = UIScreen.main.bounds
    private let descriptionTitles = ["Edible Parts: ", "Class: ", "Family: ", "Genus: ", "Kingdom: ", "Order: ", "Phylum: "]
    private let descriptionBodys = ["seed heads", "Magnoliopsida", "Asteraceae", "Araceae", "Plantae", "Asterales", "Tracheophyta"]
    
    var body: some View {
        VStack {
            Image("PlantDetail")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: screen.width/1.02)
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, Int(screen.height) != 667 ? screen.height/29.13: -30)
                .overlay(alignment: .top, content: {
                    Text("Plant Up".changeLocale(lang: language))
                        .font(.custom("Geologica", size: 18))
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .overlay(alignment: .leading, content: {
                            HStack {
                                Image("BackArrow")
                                Text("Back")
                                    .font(.custom("Geologica", size: 18))
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                            }
                            .padding(4)
                            .padding(.trailing, 6)
                            .background {
                                Color.white
                            }
                            .cornerRadius(42)
                            .onTapGesture {
                                presentationMode.wrappedValue.dismiss()
                            }
                        })
                        .overlay(alignment: .trailing) {
                            HStack(spacing: 12) {
                                Image(isFav ? "heartFill": "heart")
                                    .resizable()
                                    .frame(width: 32, height: 32)
                                    .onTapGesture {
                                        withAnimation(.spring(duration: 0.2)) {
                                            isFav.toggle()
                                        }
                                    }
                                
                                Image("trashbin")
                            }
                            
                        }
                        .padding(.top, Int(screen.height) != 667 ? 60: 10)
                        .padding(.horizontal, 17)
                    
                })
                .overlay(alignment: .top) {
                    Rectangle()
                        .foregroundStyle(.white)
                        .overlay {
                            ScrollView {
                                VStack(spacing: 24) {
                                    Text("Monstera Plant")
                                        .font(.custom("Geologica", size: 18))
                                        .fontWeight(.medium)
                                        .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                                    
                                    Text("Monstera - large tropical plants, vines; genus of the Araceae family. Monstera. Monstera deliciosa. Attractive monstera.")
                                        .font(.custom("Geologica", size: 14))
                                        .fontWeight(.light)
                                        .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                                    
                                    VStack(spacing: 15) {
                                        HStack(spacing: 15) {
                                            HStack(spacing: 18) {
                                                Image("roomTemp")
                                                
                                                VStack(alignment: .leading, spacing: 10) {
                                                    Text("Room Temp.")
                                                        .font(.custom("Geologica", size: 14))
                                                        .fontWeight(.light)
                                                    
                                                    Text("20°C")
                                                        .font(.custom("Geologica", size: 16))
                                                        .fontWeight(.medium)
                                                }
                                            }
                                            .frame(maxWidth: 174, alignment: .leading)
                                            .frame(height: 70)
                                            .padding(.horizontal, 10)
                                            .background(Color(red: 247/255, green: 245/255, blue: 244/255))
                                            .cornerRadius(16)
                                            
                                            HStack(spacing: 18) {
                                                Image("roomLight")
                                                
                                                VStack(alignment: .leading, spacing: 10) {
                                                    Text("Room light")
                                                        .font(.custom("Geologica", size: 14))
                                                        .fontWeight(.light)
                                                    
                                                    Text("90-100%")
                                                        .font(.custom("Geologica", size: 16))
                                                        .fontWeight(.medium)
                                                }
                                            }
                                            .frame(maxWidth: 174, alignment: .leading)
                                            .frame(height: 70)
                                            .padding(.horizontal, 10)
                                            .background(Color(red: 247/255, green: 245/255, blue: 244/255))
                                            .cornerRadius(16)
                                            
                                        }
                                        .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                                        
                                        HStack(spacing: 15) {
                                            HStack(spacing: 18) {
                                                Image("watering")
                                                
                                                VStack(alignment: .leading, spacing: 10) {
                                                    Text("Watering")
                                                        .font(.custom("Geologica", size: 14))
                                                        .fontWeight(.light)
                                                    
                                                    Text("1-2/week")
                                                        .font(.custom("Geologica", size: 16))
                                                        .fontWeight(.medium)
                                                }
                                            }
                                            .frame(maxWidth: 174, alignment: .leading)
                                            .frame(height: 70)
                                            .padding(.horizontal, 10)
                                            .background(Color(red: 247/255, green: 245/255, blue: 244/255))
                                            .cornerRadius(16)
                                            
                                            HStack(spacing: 18) {
                                                Image("height")
                                                
                                                VStack(alignment: .leading, spacing: 10) {
                                                    Text("Height")
                                                        .font(.custom("Geologica", size: 14))
                                                        .fontWeight(.light)
                                                    
                                                    Text("≈ 2 m")
                                                        .font(.custom("Geologica", size: 16))
                                                        .fontWeight(.medium)
                                                }
                                            }
                                            .frame(maxWidth: 174, alignment: .leading)
                                            .frame(height: 70)
                                            .padding(.horizontal, 10)
                                            .background(Color(red: 247/255, green: 245/255, blue: 244/255))
                                            .cornerRadius(16)
                                            
                                        }
                                        .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                                        
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 16) {
                                        ForEach(0..<descriptionBodys.count) { index in
                                            HStack(spacing: 0) {
                                                Text(descriptionTitles[index])
                                                    .font(.custom("Geologica", size: 16))
                                                    .fontWeight(.medium)
                                                    .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                                                
                                                Text(descriptionBodys[index])
                                                    .font(.custom("Geologica", size: 14))
                                                    .fontWeight(.light)
                                                    .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                                                
                                            }
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    
                                    Text("Similar")
                                        .font(.custom("Geologica", size: 18))
                                        .fontWeight(.bold)
                                        .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    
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
                                    }
                                    .padding(.bottom, 34)
                                    
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 20)
                            }
                        }
                        .clipShape(RoundedCorner(radius: 35, corners: [.topRight, .topLeft]))
                        .frame(width: screen.width, height: screen.height/1.9)
                        .padding(.top, screen.height/2)
                        .ignoresSafeArea()
                        
                }
                .padding(.bottom)
            
        }
        .navigationBarBackButtonHidden()
        .frame(width: screen.width, height: screen.height)
        .background(Color(red: 56/255, green: 147/255, blue: 83/255))
        .onAppear {
            withAnimation(.spring(duration: 0.2)) {
                showBar = false
            }
        }
        .onDisappear {
            withAnimation(.spring(duration: 0.2)) {
                showBar = true
            }
        }
        
    }
}

#Preview {
    PlantDetail()
}
