






import SwiftUI

struct Detail: View {
    @State private var minHeight: CGFloat = 200
    @Binding var searched: Bool
    @Binding var searchView: Bool
    @Binding var result: ScanResult?
    @State private var showDetails: Facts = Facts(id: UUID(), title: "", description: "")
    @State private var lifeCicle = 0
    @State private var offset: CGFloat = .zero
    var body: some View {
        if let result = result {
            
            VStack(spacing: 27) {

                HStack(spacing: 11) {
                    HStack(spacing: 11.54) {
                        Image("man")
                            .frame(width: 46.17, height: 46.17)
                            .background(Color(red: 0.88, green: 0.96, blue: 0.81))
                            .clipShape(Circle())
                            .padding([.top, .leading, .bottom], 4.81)
                        
                        Text(result.isHarmfulForHuman)
                            .font(.geologica(size: 13.64346))
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white)
                    .clipShape(Capsule())
                    
                    HStack(spacing: 11.54) {
                        Image("plant")
                            .frame(width: 46.17, height: 46.17)
                            .background(Color(red: 0.88, green: 0.96, blue: 0.81))
                            .clipShape(Circle())
                            .padding([.top, .leading, .bottom], 4.81)
                        
                        Text(result.isHarmfulForPlant)
                            .font(.geologica(size: 13.64346))
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white)
                    .clipShape(Capsule())
                    
                }
                .padding(.horizontal)
                .padding(.top, 35)
                

                VStack(spacing: 23) {
                    HStack(spacing: 6) {
                        Text("Photos".translate())
                            .font(.geologica(size: 18, weight: .bold))
                            .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
                            .padding(.leading)
                        
                        Text("\(result.photos.count)")
                            .font(.geologica(size: 18, weight: .semibold))
                            .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11).opacity(0.38))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(result.photos, id: \.self) { photo in
                                NavigationLink {
                                    PhotosView(photos: result.photos)
                                } label: {
                                    AsyncImage(url: URL(string: photo))
                                        .scaledToFill()
                                        .frame(width: 148, height: 184)
                                        .clipShape(RoundedRectangle(cornerRadius: 26))
                                        .padding(.leading, photo == result.photos.first ? 16: 0)
                                }
                            }
                        }
                    }
                }
                

                VStack(spacing: 23) {
                    Text("Specifications".translate())
                        .font(.geologica(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading)
                    
                    VStack(spacing: 9) {
                        
                        VStack(alignment: .leading, spacing: 5.58) {
                            Text("Adult size".translate())
                                .font(.geologica(size: 15.87402, weight: .medium))
                            
                            Text(result.spec.adultSize)
                                .font(.geologica(size: 15.70817, weight: .light))
                                .opacity(0.51)
                        }
                        .padding(.horizontal, 22)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                        
                        VStack(alignment: .leading, spacing: 5.58) {
                            Text("Colors".translate())
                                .font(.geologica(size: 15.87402, weight: .medium))
                                .padding(.leading, 22)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    Text(result.spec.colors)
                                        .foregroundStyle(.black.opacity(0.51))
                                        .font(.geologica(size: 15.70817))
                                        .padding(.vertical, 10)
                                        .padding(.horizontal, 22)
                                        .frame(maxWidth: .infinity)
                                }
                                .padding(.horizontal, 22)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 16)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                        
                        VStack(alignment: .leading, spacing: 5.58) {
                            Text("Living environment".translate())
                                .font(.geologica(size: 15.87402, weight: .medium))
                            
                            Text(result.spec.livingEnvironment)
                                .font(.geologica(size: 15.70817, weight: .light))
                                .opacity(0.51)
                            
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 16)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                        
                        
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(.black)
                    
                }
                .padding(.horizontal)
                .foregroundColor(Color(red: 0.22, green: 0.22, blue: 0.22))
                

                VStack(spacing: 23) {
                    Text("Interesting Facts".translate())
                        .font(.geologica(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    VStack(spacing: 9) {
                        ForEach(result.facts, id: \.self) { item in
                            VStack(spacing: 20.45) {
                                HStack {
                                    Text(item.title)
                                        .font(.geologica(size: 15.87, weight: .medium))
                                        .foregroundStyle(.black)
                                    
                                    Spacer()
                                    
                                    Image("arrowRight")
                                        .rotationEffect(.degrees(showDetails == item ? -90: 90))
                                        .opacity(0.3)
                                }
                                
                                if showDetails == item {
                                    Text(item.description)
                                        .font(.geologica(size: 15.71, weight: .light))
                                        .foregroundStyle(.black.opacity(0.51))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 20)
                            .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                            .clipShape(RoundedRectangle(cornerRadius: 21))
                            .onTapGesture {
                                withAnimation(.spring(duration: 0.2)) {
                                    if showDetails != item {
                                        showDetails = item
                                    } else {
                                        showDetails = Facts(title: "", description: "")
                                    }
                                }
                            }
                            
                        }
                    }
                    
                }
                .padding(.horizontal)
                

                VStack(spacing: 23) {
                    Text("Life cycle".translate())
                        .font(.geologica(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    VStack(spacing: 19) {
                        Text(result.lifeCycle)
                            .font(.geologica(size: 15.71, weight: .light))
                            .foregroundStyle(.black.opacity(0.51))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 17)
                            .padding(.horizontal, 22)
                            .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                            .clipShape(RoundedRectangle(cornerRadius: 26))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal)
                .foregroundStyle(.black)
                

                VStack(spacing: 23) {
                    Text("Appearance".translate())
                        .font(.geologica(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(result.appearance)
                        .font(.geologica(size: 15.71, weight: .light))
                        .foregroundStyle(.black.opacity(0.51))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .padding(.horizontal, 22)
                        .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                }
                .padding(.horizontal)
                

                VStack(spacing: 23) {
                    Text("Description".translate())
                        .font(.geologica(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(result.description)
                        .font(.geologica(size: 15.71, weight: .light))
                        .foregroundStyle(.black.opacity(0.51))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .padding(.horizontal, 22)
                        .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                }
                .padding(.horizontal)
                

                VStack(spacing: 23) {
                    Text("The wonders of the insect body".translate())
                        .font(.geologica(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    VStack(spacing: 21.38) {
                        Text(result.wonders.description)
                            .font(.geologica(size: 15.71, weight: .light))
                            .foregroundStyle(.black.opacity(0.51))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 17)
                    .padding(.horizontal, 22)
                    .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                    .clipShape(RoundedRectangle(cornerRadius: 26))
                }
                .padding(.horizontal)
                

                VStack(spacing: 23) {
                    Text("Popular questions".translate())
                        .font(.geologica(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    VStack(spacing: 9) {
                        ForEach(result.popularQuestions) { item in
                            VStack(spacing: 20.45) {
                                HStack {
                                    Text(item.title)
                                        .font(.geologica(size: 15.87, weight: .medium))
                                        .foregroundStyle(.black)
                                    
                                    Spacer()
                                    
                                    Image("arrowRight")
                                        .rotationEffect(.degrees(showDetails == item ? -90: 90))
                                        .opacity(0.3)
                                }
                                
                                if showDetails == item {
                                    Text(item.description)
                                        .font(.geologica(size: 15.71, weight: .light))
                                        .foregroundStyle(.black.opacity(0.51))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 20)
                            .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                            .clipShape(RoundedRectangle(cornerRadius: 21))
                            .onTapGesture {
                                withAnimation(.spring(duration: 0.2)) {
                                    if showDetails != item {
                                        showDetails = item
                                    } else {
                                        showDetails = Facts(title: "", description: "")
                                    }
                                }
                            }
                            
                        }
                    }
                    
                }
                .padding(.horizontal)
                

                VStack(spacing: 23) {
                    Text("Effects".translate())
                        .font(.geologica(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    VStack(spacing: 9) {
                        ForEach(result.effect) { item in
                            VStack(spacing: 20.45) {
                                HStack {
                                    Text(item.title)
                                        .font(.geologica(size: 15.87, weight: .medium))
                                        .foregroundStyle(.black)
                                    
                                    Spacer()
                                    
                                    Image("arrowRight")
                                        .rotationEffect(.degrees(showDetails == item ? -90: 90))
                                        .opacity(0.3)
                                }
                                
                                if showDetails == item {
                                    Text(item.description)
                                        .font(.geologica(size: 15.71, weight: .light))
                                        .foregroundStyle(.black.opacity(0.51))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 20)
                            .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                            .clipShape(RoundedRectangle(cornerRadius: 21))
                            .onTapGesture {
                                withAnimation(.spring(duration: 0.2)) {
                                    if showDetails != item {
                                        showDetails = item
                                    } else {
                                        showDetails = Facts(title: "", description: "")
                                    }
                                }
                            }
                            
                        }
                    }
                    
                }
                .padding(.horizontal)
                

                VStack(spacing: 23) {
                    Text("Where to find".translate())
                        .font(.geologica(size: 18, weight: .bold))
                        .foregroundColor(Color(red: 0.11, green: 0.11, blue: 0.11))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(result.whereToFind)
                        .font(.geologica(size: 15.71, weight: .light))
                        .foregroundStyle(.black.opacity(0.51))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .padding(.horizontal, 22)
                        .background(Color(red: 0.98, green: 0.99, blue: 0.97))
                        .clipShape(RoundedRectangle(cornerRadius: 26))
                }
                .padding(.horizontal)
                
            }
            .padding(.bottom, 120)
            
        }
    }
    
}
