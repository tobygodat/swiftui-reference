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

/// Which of .tint, .accentColor and Color.accentColor reaches what.
struct Bars: View {
    let name: String
    var body: some View {
        HStack(spacing: 4) {
            Color.accentColor.frame(width: 40, height: 14).spot("\(name) accent color")
            Rectangle().fill(.tint).frame(width: 40, height: 14).spot("\(name) tint style")
            Rectangle().frame(width: 40, height: 14).spot("\(name) no style")
            Button { } label: { Rectangle().frame(width: 40, height: 14) }.spot("\(name) button")
            Button { } label: { Text("       ") }.buttonStyle(.borderedProminent).controlSize(.mini).spot("\(name) prominent")
            ProgressView(value: 1).frame(width: 40).spot("\(name) progress")
        }
    }
}

struct TintPixels: View {
    @State private var spots: [String: CGRect] = [:]
    @State private var on = false

    var body: some View {
        VStack(spacing: 8) {
            Button("Read") {
                readPixels(spots.sorted { $0.key < $1.key }.map { ($0.key, CGPoint(x: $0.value.midX, y: $0.value.midY)) })
            }
            Button("Change") { on.toggle() }
            Bars(name: "a plain")
            Bars(name: "b tint red").tint(.red)
            Bars(name: "c accent red").accentColor(.red)
            Bars(name: "d tint in accent").tint(.red).accentColor(.green)
            Bars(name: "e accent in tint").accentColor(.red).tint(.green)
            Bars(name: "f tint nil").tint(Color?.none).tint(.red)
            Bars(name: "g accent nil").accentColor(nil).accentColor(.red)
            Bars(name: "h changes").tint(on ? .purple : .orange)
            Toggle("i", isOn: .constant(true)).labelsHidden().accentColor(.red).frame(width: 70).spot("i toggle accent")
            Toggle("j", isOn: .constant(true)).labelsHidden().tint(.red).frame(width: 70).spot("j toggle tint")
        }
        .onPreferenceChange(Spot.self) { value in Task { @MainActor in spots = value } }
    }
}
