






import Foundation
import UIKit

final class APIService: ObservableObject {
    @Published var responseError = ""
    @Published var isLoading = false
}

extension APIService {
    
    func getInfo(image: UIImage, language: String) async -> plantInfo? {
        isLoading = true
        let basicURL = ""
        var multipart = MultipartRequest()
        let newImage = image
        if let dataImage = newImage.jpegData(compressionQuality: 0.4) {
            multipart.add(
                key: "image",
                fileName: "image.png",
                fileMimeType: "image/png",
                fileData: dataImage
            )
            multipart.add(key: "language", value: language)
        }
        guard let url = URL(string: "\(basicURL)") else { responseError = "Oops! Looks like something went wrong. Can you please check your internet connection and try again? Thank you! :)".changeLocale(lang: language); isLoading = false; return nil}
        print(url)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(multipart.httpContentTypeHeadeValue, forHTTPHeaderField: "Content-Type")
        request.httpBody = multipart.httpBody
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let response = response as? HTTPURLResponse {
                let statusCode = response.statusCode
                print(response, statusCode)
                if statusCode == 200 {
                    print(200)
                    if let JSONString = String(data: data, encoding: String.Encoding.utf8) {
                        print(JSONString)
                    }
                    let responseMod: plantInfo = try JSONDecoder().decode(plantInfo.self, from: data)
                    print(responseMod)
                    isLoading = false
                    print("success")
                    return responseMod
                } else {
                    isLoading = false
                    responseError = "Oops! Looks like something went wrong. Can you please check your internet connection and try again? Thank you! :)".changeLocale(lang: language)
                    print("error1")
                }
            }
        } catch {
            isLoading = false
            responseError = "We couldn't identify the plant disease in the photo. Try taking a clearer picture".changeLocale(lang: language)
            print(error)
            print("error2")
        }
        isLoading = false
        return nil
    }
}

public extension Data {
    
    mutating func append(
        _ string: String,
        encoding: String.Encoding = .utf8
    ) {
        guard let data = string.data(using: encoding) else {
            return
        }
        append(data)
    }
}

public struct MultipartRequest {
    
    public let boundary: String
    
    private let separator: String = "\r\n"
    private var data: Data
    
    public init(boundary: String = UUID().uuidString) {
        self.boundary = boundary
        self.data = .init()
    }
    
    private mutating func appendBoundarySeparator() {
        data.append("--\(boundary)\(separator)")
    }
    
    private mutating func appendSeparator() {
        data.append(separator)
    }
    
    private func disposition(_ key: String) -> String {
        "Content-Disposition: form-data; name=\"\(key)\""
    }
    
    public mutating func add(
        key: String,
        value: String
    ) {
        appendBoundarySeparator()
        data.append(disposition(key) + separator)
        appendSeparator()
        data.append(value + separator)
    }
    
    public mutating func add(
        key: String,
        fileName: String,
        fileMimeType: String,
        fileData: Data
    ) {
        appendBoundarySeparator()
        data.append(disposition(key) + "; filename=\"\(fileName)\"" + separator)
        data.append("Content-Type: \(fileMimeType)" + separator + separator)
        data.append(fileData)
        appendSeparator()
    }
    
    public var httpContentTypeHeadeValue: String {
        "multipart/form-data; boundary=\(boundary)"
    }
    
    public var httpBody: Data {
        var bodyData = data
        bodyData.append("--\(boundary)--")
        return bodyData
    }
}
