import SwiftUI
import UIKit

/// Draws the whole window at 1 pixel per point and reads single pixels.
@MainActor func readPixels(_ points: [(String, CGPoint)]) {
    guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
          let window = scene.windows.first(where: \.isKeyWindow) else { return print("no window") }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.preferredRange = .standard
    let size = window.bounds.size
    let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
    }
    let (width, height) = (Int(size.width), Int(size.height))
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.draw(image.cgImage!, in: CGRect(origin: .zero, size: size))
    }
    for (name, point) in points {
        let at = (Int(point.y) * width + Int(point.x)) * 4
        print(name, bytes[at..<at + 3].map { String(format: "%02x", $0) }.joined())
    }
}

struct Spot: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) { value.merge(nextValue()) { $1 } }
}

extension View {
    /// Reports where the view is, so that its pixels can be found.
    func spot(_ name: String) -> some View {
        background(GeometryReader { Color.clear.preference(key: Spot.self, value: [name: $0.frame(in: .global)]) })
    }
}

/// The colors of a filled button that is off. The block takes the color that the title would have.
struct DisabledPixels: View {
    @State private var spots: [String: CGRect] = [:]

    private func order(_ name: String) -> some View {
        Button { } label: { HStack { Text("Place order"); Rectangle().frame(width: 16, height: 16).spot("\(name) title color") } }
            .buttonStyle(.borderedProminent).spot("\(name) button")
    }

    var body: some View {
        VStack(spacing: 14) {
            Button("Read") {
                readPixels(spots.sorted { $0.key < $1.key }.map { name, frame in
                    (name, CGPoint(x: name.hasSuffix("button") ? frame.minX + 8 : frame.midX, y: frame.midY))
                })
            }
            Button("Place order") { }.buttonStyle(.borderedProminent).tint(.green).disabled(true)
            order("green off").tint(.green).disabled(true)
            order("green on").tint(.green)
            order("plain off").disabled(true)
            order("plain on")
            order("red off").tint(.red).disabled(true)
        }
        .onPreferenceChange(Spot.self) { value in Task { @MainActor in spots = value } }
    }
}
