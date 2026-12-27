import SwiftUI

/// Corners rounder than the view is high. Prints how much of each row of pixels is covered, from the top to the middle.
struct RoundPixels: View {
    private let forms: [(String, AnyView)] = [
        ("clip rounded 32", AnyView(Color.black.frame(width: 48, height: 34).clipShape(RoundedRectangle(cornerRadius: 32)))),
        ("corner radius 32", AnyView(Color.black.frame(width: 48, height: 34).cornerRadius(32))),
        ("fill rounded 32", AnyView(RoundedRectangle(cornerRadius: 32).frame(width: 48, height: 34))),
        ("fill circular 32", AnyView(RoundedRectangle(cornerRadius: 32, style: .circular).frame(width: 48, height: 34))),
        ("clip rounded 17", AnyView(Color.black.frame(width: 48, height: 34).clipShape(RoundedRectangle(cornerRadius: 17)))),
        ("clip rounded 14", AnyView(Color.black.frame(width: 48, height: 34).clipShape(RoundedRectangle(cornerRadius: 14)))),
        ("capsule", AnyView(Capsule().frame(width: 48, height: 34))),
        ("capsule circular", AnyView(Capsule(style: .circular).frame(width: 48, height: 34))),
        ("ellipse", AnyView(Ellipse().frame(width: 48, height: 34))),
    ]
    var body: some View {
        VStack(spacing: 10) {
            ForEach(forms, id: \.0) { name, form in form.accessibilityElement().accessibilityLabel(name) }
        }
        .onAppear {
            for (name, form) in forms { print(name, rows(form)) }
        }
    }

    private func rows(_ form: AnyView) -> String {
        guard let image = ImageRenderer(content: form).cgImage else { return "no image" }
        var bytes = [UInt8](repeating: 0, count: image.width * image.height)
        bytes.withUnsafeMutableBytes { buffer in
            CGContext(data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width,
                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
                .draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        }
        return (0..<(image.height + 1) / 2).map { row in
            String(format: "%.1f", Double(bytes[row * image.width..<(row + 1) * image.width].reduce(0) { $0 + Int($1) }) / 255)
        }.joined(separator: " ")
    }
}
