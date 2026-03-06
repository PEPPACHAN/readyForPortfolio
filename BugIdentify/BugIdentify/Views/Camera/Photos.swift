






import SwiftUI

struct PhotosView: View {
    @Environment(\.presentationMode) private var pres
    @State private var photoIndex: Int = 0
    var photos: [String]
    
    var body: some View {
        VStack {
            Text("\("Photo".translate()) \(photoIndex+1)/\(photos.count)")
                .font(.geologica(size: 14.33227))
                .foregroundStyle(.white)
                .padding(.vertical, 11)
                .padding(.horizontal, 23)
                .background(Color(red: 0.09, green: 0.09, blue: 0.09))
                .clipShape(Capsule())
                .frame(maxWidth: .size.width-32)
                .overlay(alignment: .leading) {
                    Button {
                        pres.wrappedValue.dismiss()
                    } label: {
                        Image("back button cam")
                    }
                }
                .padding(.bottom, 13)
            
            HStack(spacing: 0) {
                ForEach(photos, id: \.self) { photo in
                    AsyncImage(url: URL(string: photo)) { image in
                        switch image {
                        case .empty:
                            Rectangle()
                                .foregroundStyle(Color(red: 0.07, green: 0.07, blue: 0.07))
                                .frame(width: .size.width, height: .size.height/1.42)

                                .offset(x: -.size.width*CGFloat(photoIndex))
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(width: .size.width, height: .size.height/1.42)

                                .offset(x: -.size.width*CGFloat(photoIndex))
                        case .failure(let error):
                            Rectangle()
                                .foregroundStyle(Color(red: 0.07, green: 0.07, blue: 0.07))
                                .frame(width: .size.width, height: .size.height/1.42)
                                .overlay(content: {
                                    Text(error.localizedDescription)
                                        .foregroundStyle(.white)
                                        .font(.geologica(size: 15))
                                })

                                .offset(x: -.size.width*CGFloat(photoIndex))
                            
                        @unknown default:
                            Rectangle()
                                .foregroundStyle(Color(red: 0.07, green: 0.07, blue: 0.07))
                                .frame(width: .size.width, height: .size.height/1.42)
                                .offset(x: .size.width*2)
                                .offset(x: -.size.width*CGFloat(photoIndex))
                        }
                    }
                        
                }
            }
            
            HStack {
                Button {
                    if photoIndex != 0 {
                        withAnimation(.spring(duration: 0.2)) {
                            photoIndex -= 1
                        }
                    }
                } label: {
                    Image("back button cam")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 69.09, height: 69.09)
                }
                
                Button {
                    if photoIndex+1 != photos.count {
                        withAnimation(.spring(duration: 0.2)) {
                            photoIndex += 1
                        }
                    }
                } label: {
                    Image("back button cam")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 69.09, height: 69.09)
                        .rotationEffect(.degrees(180))
                }
                
            }
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    MainView()
}
