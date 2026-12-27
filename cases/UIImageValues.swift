import SwiftUI
import UIKit

@MainActor func drawing(_ size: CGSize, scale: CGFloat) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = scale
    return UIGraphicsImageRenderer(size: size, format: format).image { context in
        UIColor.systemRed.setFill()
        context.fill(CGRect(origin: .zero, size: size))
    }
}

struct UIImageValues: View {
    let picture = drawing(CGSize(width: 40, height: 20), scale: 2)
    var body: some View {
        VStack {
            Image(uiImage: picture).accessibilityLabel("plain")
            Image(uiImage: picture).resizable().frame(width: 60, height: 60).accessibilityLabel("stretched")
            Image(uiImage: picture).resizable().scaledToFit().frame(width: 100, height: 100).accessibilityLabel("fitted")
            Image(uiImage: UIImage()).accessibilityLabel("empty")
            Button("Describe") {
                print(picture.size, picture.scale, picture.cgImage.map { "\($0.width) \($0.height)" } ?? "nil", picture.imageOrientation.rawValue)
                let png = picture.pngData()!
                let again = UIImage(data: png)
                print("png", again?.size as Any, again?.scale as Any, UIImage(data: png, scale: 2)?.size as Any)
                print("jpeg", UIImage(data: picture.jpegData(compressionQuality: 0.5)!)?.size as Any)
                print("bad", UIImage(data: Data([1, 2, 3])) as Any, UIImage(named: "no such image") as Any, UIImage(systemName: "no such symbol") as Any)
                print("symbol", UIImage(systemName: "star") != nil, UIImage().size, UIImage().pngData() as Any)
            }
        }
    }
}
