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

/// What each style and control looks like in light and dark. Thin things are read at their middle.
struct DarkPixels: View {
    @State private var dark = false
    @State private var page = 0
    @State private var spots: [String: CGRect] = [:]
    @State private var text = ""

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Button("Read") {
                    let middles = spots.sorted { $0.key < $1.key }.map { ($0.key, CGPoint(x: $0.value.midX, y: $0.value.midY)) }
                    let edges = spots.sorted { $0.key < $1.key }.filter { $0.key.hasPrefix("control") }
                        .map { ("\($0.key) near its left edge", CGPoint(x: $0.value.minX + 8, y: $0.value.midY)) }
                    readPixels(middles + edges + [("page", CGPoint(x: 5, y: 500)), ("top", CGPoint(x: 5, y: 5))])
                }
                Button("Dark") { dark.toggle() }
                Button("Next") { page += 1 }
            }
            switch page {
            case 0:
                Group {
                    Rectangle().fill(.primary).spot("primary")
                    Rectangle().fill(.secondary).spot("secondary")
                    Rectangle().fill(.tertiary).spot("tertiary")
                    Rectangle().fill(.quaternary).spot("quaternary")
                    Rectangle().fill(.quinary).spot("quinary")
                    Rectangle().fill(.background).spot("background")
                    Rectangle().fill(.tint).spot("tint")
                    Rectangle().fill(.separator).spot("separator")
                    Rectangle().fill(.placeholder).spot("placeholder")
                    Rectangle().fill(.link).spot("link")
                }.frame(width: 200, height: 14)
                Group {
                    Rectangle().fill(.ultraThinMaterial).spot("ultraThin")
                    Rectangle().fill(.thinMaterial).spot("thin")
                    Rectangle().fill(.regularMaterial).spot("regular")
                    Rectangle().fill(.thickMaterial).spot("thick")
                    Rectangle().fill(.ultraThickMaterial).spot("ultraThick")
                    Rectangle().fill(.bar).spot("bar")
                    Color(.systemBackground).spot("systemBackground")
                    Color(.secondarySystemBackground).spot("secondarySystemBackground")
                    Color.red.opacity(0.5).spot("half red")
                    Rectangle().spot("no style")
                }.frame(width: 200, height: 14)
                Color.red.colorScheme(.dark).frame(width: 200, height: 14).spot("red in dark")
                Color.red.colorScheme(.light).frame(width: 200, height: 14).spot("red in light")
                Rectangle().fill(.background).colorScheme(.dark).frame(width: 200, height: 14).spot("background in dark")
                Rectangle().frame(width: 200, height: 14).shadow(radius: 4).spot("with a shadow")
            case 1:
                Toggle("On", isOn: .constant(true)).labelsHidden().spot("control toggle on")
                Toggle("Off", isOn: .constant(false)).labelsHidden().spot("control toggle off")
                Button("       ") {}.buttonStyle(.bordered).spot("control bordered")
                Button("       ") {}.buttonStyle(.borderedProminent).spot("control prominent")
                Button("       ") {}.buttonStyle(.bordered).disabled(true).spot("control bordered disabled")
                Button("       ") {}.buttonStyle(.borderedProminent).disabled(true).spot("control prominent disabled")
                Button("       ", role: .destructive) {}.buttonStyle(.bordered).spot("control destructive")
                TextField("", text: $text).textFieldStyle(.roundedBorder).frame(width: 200).spot("control field")
                Slider(value: .constant(0.5)).frame(width: 200).spot("control slider")
                Slider(value: .constant(0.9)).frame(width: 200).spot("control slider far")
                Stepper("", value: .constant(1)).labelsHidden().spot("control stepper")
                Picker("", selection: .constant(1)) { Text("  ").tag(1); Text("  ").tag(2); Text("  ").tag(3) }
                    .pickerStyle(.segmented).frame(width: 240).spot("control segments")
                ProgressView(value: 0.2).frame(width: 200).spot("control progress")
                VStack { Divider() }.frame(width: 200).spot("divider")
            case 2:
                List { Text(" ").frame(maxWidth: .infinity).spot("list row"); Text(" ") }
            default:
                List { Text(" ").frame(maxWidth: .infinity).spot("plain row"); Text(" ") }.listStyle(.plain)
            }
        }
        .onPreferenceChange(Spot.self) { value in Task { @MainActor in spots = value } }
        .preferredColorScheme(dark ? .dark : .light)
    }
}
