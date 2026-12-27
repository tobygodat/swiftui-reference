import SwiftUI

let red = Color(red: 1, green: 0, blue: 0)
let green = Color(red: 0, green: 1, blue: 0)
let blue = Color(red: 0, green: 0, blue: 1)

let names = [
    "down",
    "across",
    "diagonal",
    "partway",
    "backwards",
    "stops",
    "stops in a gradient",
    "to clear",
    "to translucent",
    "black to clear",
    "one color",
    "same points",
    "radial",
    "radial start",
    "elliptical",
    "angular",
    "angular part",
    "in a circle",
    "short style",
    "bare gradient",
    "stroke",
    "background",
    "opacity",
    "foreground",
]

struct Sample: View {
    let name: String
    var body: some View {
        switch name {
        case "down":
            LinearGradient(colors: [red, blue], startPoint: .top, endPoint: .bottom)
        case "across":
            LinearGradient(gradient: Gradient(colors: [red, green, blue]), startPoint: .leading, endPoint: .trailing)
        case "diagonal":
            LinearGradient(colors: [red, blue], startPoint: .topLeading, endPoint: .bottomTrailing).frame(width: 100, height: 50)
        case "partway":
            LinearGradient(colors: [red, blue], startPoint: UnitPoint(x: 0.25, y: 0), endPoint: UnitPoint(x: 0.75, y: 0))
        case "backwards":
            LinearGradient(colors: [red, blue], startPoint: .bottom, endPoint: .top)
        case "stops":
            LinearGradient(stops: [.init(color: red, location: 0.2), .init(color: green, location: 0.2), .init(color: blue, location: 0.8)], startPoint: .leading, endPoint: .trailing)
        case "stops in a gradient":
            LinearGradient(gradient: Gradient(stops: [.init(color: red, location: 0.5), .init(color: blue, location: 1)]), startPoint: .leading, endPoint: .trailing)
        case "to clear":
            LinearGradient(colors: [red, .clear], startPoint: .leading, endPoint: .trailing)
        case "to translucent":
            LinearGradient(colors: [red, blue.opacity(0)], startPoint: .leading, endPoint: .trailing)
        case "black to clear":
            LinearGradient(colors: [.black.opacity(0.8), .clear], startPoint: .bottom, endPoint: .top)
        case "one color":
            LinearGradient(colors: [red], startPoint: .leading, endPoint: .trailing)
        case "same points":
            LinearGradient(colors: [red, blue], startPoint: .top, endPoint: .top)
        case "radial":
            RadialGradient(colors: [red, blue], center: .center, startRadius: 0, endRadius: 50)
        case "radial start":
            RadialGradient(gradient: Gradient(colors: [red, blue]), center: .topLeading, startRadius: 20, endRadius: 80)
        case "elliptical":
            EllipticalGradient(colors: [red, blue]).frame(width: 100, height: 50)
        case "angular":
            AngularGradient(colors: [red, blue], center: .center)
        case "angular part":
            AngularGradient(gradient: Gradient(colors: [red, blue]), center: .center, startAngle: .degrees(0), endAngle: .degrees(180))
        case "in a circle":
            Circle().fill(LinearGradient(colors: [red, blue], startPoint: .top, endPoint: .bottom)).frame(width: 60, height: 60)
        case "short style":
            Circle().fill(.linearGradient(colors: [red, blue], startPoint: .top, endPoint: .bottom))
        case "bare gradient":
            Rectangle().fill(Gradient(colors: [red, blue]))
        case "stroke":
            Rectangle().stroke(LinearGradient(colors: [red, blue], startPoint: .top, endPoint: .bottom), lineWidth: 20).frame(width: 60, height: 60)
        case "background":
            Color.clear.frame(width: 60, height: 60).background(LinearGradient(colors: [red, blue], startPoint: .leading, endPoint: .trailing))
        case "opacity":
            LinearGradient(colors: [red, blue], startPoint: .leading, endPoint: .trailing).opacity(0.5)
        case "foreground":
            VStack(spacing: 0) { Rectangle(); Rectangle().padding(.horizontal, 20) }.foregroundStyle(LinearGradient(colors: [red, blue], startPoint: .top, endPoint: .bottom))
        default: Color.clear
        }
    }
}

extension Sample {
    /// Draws the sample on white, 100 by 100 points at 1 pixel per point, and reads every fifth pixel.
    func rows(tries: Int = 5) -> [String] {
        let renderer = ImageRenderer(content: frame(width: 100, height: 100).background(Color(red: 1, green: 1, blue: 1)))
        renderer.scale = 1
        guard let image = renderer.cgImage else { return ["no image"] }
        var bytes = [UInt8](repeating: 0, count: 40_000)
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: 100, height: 100, bitsPerComponent: 8, bytesPerRow: 400,
                                    space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image, in: CGRect(x: 0, y: 0, width: 100, height: 100))
        }
        if tries > 1, stride(from: 3, to: bytes.count, by: 4).contains(where: { bytes[$0] != 255 }) {
            return rows(tries: tries - 1)  // the background is opaque, so a clear pixel means that nothing was drawn
        }
        return stride(from: 2, to: 100, by: 5).map { y in
            var line: [(color: String, count: Int)] = []
            for x in stride(from: 2, to: 100, by: 5) {
                let at = (y * 100 + x) * 4
                let color = bytes[at..<at + 3].map { String(format: "%02x", $0) }.joined()
                if line.last?.color == color { line[line.count - 1].count += 1 } else { line.append((color, 1)) }
            }
            return line.map { $0.count == 1 ? $0.color : "\($0.color)*\($0.count)" }.joined(separator: " ")
        }
    }
}

struct GradientPixels: View {
    var body: some View {
        Text("pixels").onAppear {
            for name in names {
                var last = "", first = 0
                let rows = Sample(name: name).rows()
                for (index, row) in (rows + [""]).enumerated() where row != last {
                    if !last.isEmpty { print("\(name) \(first)-\(index - 1): \(last)") }
                    (last, first) = (row, index)
                }
            }
        }
    }
}
