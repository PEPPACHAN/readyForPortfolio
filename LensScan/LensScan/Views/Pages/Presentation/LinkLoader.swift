






import SwiftUI
import Combine

class ImageLoader: ObservableObject {
    @Published var image: UIImage?
    private var cancellable: AnyCancellable?
    private static let imageCache = NSCache<NSString, UIImage>()

    init(urlString: String? = nil) {
        if let urlString = urlString {
            loadImage(from: urlString)
        }
    }

    func loadImage(from urlString: String) {

        if let cachedImage = Self.imageCache.object(forKey: urlString as NSString) {
            image = cachedImage
            return
        }

        guard let url = URL(string: urlString) else {
            image = UIImage(named: "placeholder")
            return
        }

        cancellable = URLSession.shared.dataTaskPublisher(for: url)
            .map { (data, response) -> UIImage? in
                UIImage(data: data)
            }
            .replaceError(with: nil)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] loadedImage in
                guard let self = self else { return }
                
                if let image = loadedImage {

                    Self.imageCache.setObject(image, forKey: urlString as NSString)
                    self.image = image
                } else {
                    self.image = UIImage(named: "placeholder")
                }
            }
    }

    deinit {
        cancel()
    }
    
    private func cancel() {
        cancellable?.cancel()
    }
}
import SwiftUI

struct DownloadedImage: View {
    @StateObject private var imageLoader: ImageLoader
    let urlString: String
    let placeholder: Image
    let width: CGFloat = 164
    let height: CGFloat = 110
    let cornerRadius: CGFloat

    init(urlString: String, placeholder: Image = Image(systemName: "photo"), cornerRadius: CGFloat = 16) {
        self.urlString = urlString
        self.placeholder = placeholder
        self._imageLoader = StateObject(wrappedValue: ImageLoader(urlString: urlString))
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        ZStack {
            if let image = imageLoader.image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: width, height: height)
                    .clipped()
            } else {
                placeholder
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundColor(.gray)
                    .frame(width: width, height: height)
                    .background(.gray.opacity(0.2))
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}
