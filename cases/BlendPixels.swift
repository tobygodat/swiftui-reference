import SwiftUI

let red = Color(red: 1, green: 0, blue: 0)
let green = Color(red: 0, green: 1, blue: 0)
let blue = Color(red: 0, green: 0, blue: 1)
let mixed = Color(red: 0.8, green: 0.4, blue: 0.2)
let names = [
    "multiply",
    "screen",
    "overlay",
    "darken",
    "lighten",
    "colorDodge",
    "colorBurn",
    "softLight",
    "hardLight",
    "difference",
    "exclusion",
    "hue",
    "saturation",
    "color",
    "luminosity",
    "sourceAtop",
    "destinationOver",
    "destinationOut",
    "plusDarker",
    "plusLighter",
    "over clear",
    "in a stack",
    "stack of two",
    "grouped",
    "faded",
    "faded outside",
    "half clear",
    "clipped",
    "shadowed",
]

struct Four: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) { red; green }
            HStack(spacing: 0) { blue; mixed }
        }.frame(width: 60, height: 60)
    }
}

struct Sample: View {
    let name: String
    var body: some View {
        switch name {
        case "multiply": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.multiply) }
        case "screen": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.screen) }
        case "overlay": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.overlay) }
        case "darken": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.darken) }
        case "lighten": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.lighten) }
        case "colorDodge": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.colorDodge) }
        case "colorBurn": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.colorBurn) }
        case "softLight": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.softLight) }
        case "hardLight": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.hardLight) }
        case "difference": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.difference) }
        case "exclusion": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.exclusion) }
        case "hue": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.hue) }
        case "saturation": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.saturation) }
        case "color": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.color) }
        case "luminosity": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.luminosity) }
        case "sourceAtop": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.sourceAtop) }
        case "destinationOver": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.destinationOver) }
        case "destinationOut": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.destinationOut) }
        case "plusDarker": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.plusDarker) }
        case "plusLighter": ZStack { Four(); mixed.frame(width: 40, height: 40).blendMode(.plusLighter) }
        case "over clear": mixed.frame(width: 40, height: 40).blendMode(.multiply)
        case "in a stack": Four().overlay { VStack(spacing: 0) { mixed.frame(width: 40, height: 20).blendMode(.multiply) } }
        case "stack of two": Four().overlay { ZStack { green.frame(width: 40, height: 40); mixed.frame(width: 30, height: 30) }.blendMode(.multiply) }
        case "grouped": Four().overlay { ZStack { green.frame(width: 40, height: 40); mixed.frame(width: 30, height: 30).blendMode(.multiply) }.compositingGroup() }
        case "faded": Four().overlay { mixed.frame(width: 40, height: 40).opacity(0.5).blendMode(.multiply) }
        case "faded outside": Four().overlay { mixed.frame(width: 40, height: 40).blendMode(.multiply).opacity(0.5) }
        case "half clear": Four().overlay { mixed.opacity(0.5).frame(width: 40, height: 40).blendMode(.overlay) }
        case "clipped": Four().overlay { mixed.frame(width: 40, height: 40).blendMode(.multiply).clipShape(Circle()) }
        case "shadowed": Four().overlay { mixed.frame(width: 40, height: 40).blendMode(.multiply).shadow(color: blue, radius: 0, x: 5, y: 5) }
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

struct BlendPixels: View {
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
