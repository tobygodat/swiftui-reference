import SwiftUI

let red = Color(red: 1, green: 0, blue: 0)
let blue = Color(red: 0, green: 0, blue: 1)

let names = [
    "circle filled",
    "circle without a fill call",
    "scaled",
    "scaled wide",
    "trimmed a quarter",
    "trimmed a half",
    "trimmed three quarters",
    "line trimmed",
    "dashes scaled",
    "stroked again",
    "turned and moved",
    "as a clip",
    "over a gradient",
]

struct Bolt: Shape {
    func path(in rect: CGRect) -> Path {
        Path { $0.move(to: CGPoint(x: rect.minX, y: rect.minY)); $0.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY)) }
    }
}

/// What a stroke is once it is filled, scaled, cut or stroked again.
struct Sample: View {
    let name: String
    var body: some View {
        switch name {
        case "circle filled": Circle().stroke(style: StrokeStyle(lineWidth: 16)).fill(red).padding(10)
        case "circle without a fill call": Circle().stroke(lineWidth: 16).padding(10)
        case "scaled": Circle().stroke(lineWidth: 10).scale(1.5).fill(blue).padding(25)
        case "scaled wide": Circle().stroke(lineWidth: 10).scale(x: 1.5, y: 0.5).fill(blue).padding(25)
        case "trimmed a quarter": Circle().stroke(lineWidth: 16).trim(from: 0, to: 0.25).fill(red).padding(10)
        case "trimmed a half": Circle().stroke(lineWidth: 16).trim(from: 0, to: 0.5).fill(red).padding(10)
        case "trimmed three quarters": Circle().stroke(lineWidth: 16).trim(from: 0, to: 0.75).fill(red).padding(10)
        case "line trimmed": Bolt().stroke(style: StrokeStyle(lineWidth: 16, lineCap: .round)).trim(from: 0, to: 0.5).fill(blue).padding(10)
        case "dashes scaled": Bolt().stroke(style: StrokeStyle(lineWidth: 10, dash: [16, 10])).scale(1.5).fill(blue).padding(25)
        case "stroked again": Rectangle().stroke(lineWidth: 24).stroke(red, lineWidth: 6).padding(25)
        case "turned and moved": Rectangle().stroke(lineWidth: 12).rotation(.degrees(30)).offset(x: 10, y: 5).foregroundStyle(blue).padding(25)
        case "as a clip": Color(red: 1, green: 0, blue: 0).clipShape(Circle().stroke(lineWidth: 16)).padding(10)
        case "over a gradient": Circle().stroke(lineWidth: 16).fill(LinearGradient(colors: [red, blue], startPoint: .leading, endPoint: .trailing)).padding(10)
        default: Text("missing")
        }
    }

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

struct StrokePixels: View {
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
