import SwiftUI
import UIKit

/// The size, scale and pixels of `preparingThumbnail(of:)`, for sizes with other proportions, larger than the picture and zero.
struct Thumbnails: View {
    static func picture(_ size: CGSize) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { context in
            UIColor.blue.setFill(); context.fill(CGRect(origin: .zero, size: size))
            UIColor.red.setFill(); context.fill(CGRect(x: 0, y: 0, width: size.width / 10, height: size.height))
            UIColor.green.setFill(); context.fill(CGRect(x: size.width / 2, y: 0, width: size.width / 2, height: size.height / 10))
        }
    }

    /// The colors at the left and at the upper right, which a crop would lose.
    static func edges(_ image: CGImage) -> String {
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = CGContext(
            data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        func name(_ x: Int, _ y: Int) -> String {
            let at = (y * image.width + x) * 4, color = bytes[at..<at + 3]
            return ["red", "green", "blue"][color.firstIndex(of: color.max()!)! - at]
        }
        return "left \(name(1, image.height / 2)), upper right \(name(image.width * 3 / 4, 1))"
    }

    func show(_ name: String, _ image: UIImage?) {
        guard let image else { print(name, "nil"); return }
        guard let pixels = image.cgImage else { print(name, image.size, image.scale, "no cgImage"); return }
        print(name, image.size, image.scale, pixels.width, pixels.height, Self.edges(pixels))
    }

    var body: some View {
        Text("Pictures").onAppear {
            for size in [CGSize(width: 100, height: 100), CGSize(width: 200, height: 100)] {
                let picture = Self.picture(size)
                show("\(Int(size.width)) x \(Int(size.height))", picture)
                for (width, height) in [(40, 20), (20, 40), (300, 300), (0, 0)] {
                    show("  \(width) x \(height)", picture.preparingThumbnail(of: CGSize(width: width, height: height)))
                }
            }
        }
    }
}
