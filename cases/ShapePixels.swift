import SwiftUI

let red = Color(red: 1, green: 0, blue: 0)
let green = Color(red: 0, green: 1, blue: 0)
let blue = Color(red: 0, green: 0, blue: 1)

let names = [
    "rectangle",
    "circle",
    "capsule",
    "ellipse",
    "rounded",
    "rounded circular",
    "corner size",
    "uneven",
    "fill keeps the color around it",
    "color around a shape",
    "stroke",
    "stroke border",
    "stroke rounded",
    "stroke border rounded",
    "stroke circle",
    "stroke capsule",
    "stroke without a color",
    "stroke dashes",
    "stroke dash phase",
    "stroke border dashes",
    "stroke round joins",
    "trim",
    "trim turned",
    "trim filled",
    "trim rectangle",
    "trim capsule",
    "trim rounded",
    "inset",
    "inset circle",
    "background in shape",
    "background stroke",
    "secondary of a color",
    "secondary alone",
    "styles for each level",
    "tint",
    "background style",
]

struct Sample: View {
    let name: String
    var body: some View {
        switch name {
        case "rectangle":
            Rectangle().frame(width: 60, height: 40)
        case "circle":
            Circle().fill(red).frame(width: 60, height: 80)
        case "capsule":
            Capsule().fill(red).frame(width: 80, height: 40)
        case "ellipse":
            Ellipse().fill(red).frame(width: 80, height: 40)
        case "rounded":
            RoundedRectangle(cornerRadius: 25).fill(red).frame(width: 80, height: 60)
        case "rounded circular":
            RoundedRectangle(cornerRadius: 25, style: .circular).fill(red).frame(width: 80, height: 60)
        case "corner size":
            RoundedRectangle(cornerSize: CGSize(width: 40, height: 15)).fill(red).frame(width: 80, height: 60)
        case "uneven":
            UnevenRoundedRectangle(topLeadingRadius: 30, bottomTrailingRadius: 15).fill(red).frame(width: 80, height: 60)
        case "fill keeps the color around it":
            Circle().fill().foregroundColor(red).frame(width: 60, height: 60)
        case "color around a shape":
            VStack { Circle(); Capsule().fill(blue) }.foregroundStyle(red).padding(10)
        case "stroke":
            Rectangle().stroke(red, lineWidth: 10).frame(width: 60, height: 60)
        case "stroke border":
            Rectangle().strokeBorder(red, lineWidth: 10).frame(width: 60, height: 60)
        case "stroke rounded":
            RoundedRectangle(cornerRadius: 20).stroke(red, lineWidth: 10).frame(width: 60, height: 60)
        case "stroke border rounded":
            RoundedRectangle(cornerRadius: 20).strokeBorder(red, lineWidth: 10).frame(width: 60, height: 60)
        case "stroke circle":
            Circle().stroke(red, lineWidth: 10).frame(width: 60, height: 60)
        case "stroke capsule":
            Capsule().stroke(red, lineWidth: 10).frame(width: 80, height: 40)
        case "stroke without a color":
            Circle().stroke(lineWidth: 10).foregroundColor(red).frame(width: 60, height: 60)
        case "stroke dashes":
            Rectangle().stroke(red, style: StrokeStyle(lineWidth: 10, dash: [20, 10])).frame(width: 60, height: 60)
        case "stroke dash phase":
            Rectangle().stroke(style: StrokeStyle(lineWidth: 10, dash: [20, 10], dashPhase: 10)).frame(width: 60, height: 60)
        case "stroke border dashes":
            Circle().strokeBorder(red, style: StrokeStyle(lineWidth: 10, dash: [20])).frame(width: 80, height: 80)
        case "stroke round joins":
            Rectangle().stroke(red, style: StrokeStyle(lineWidth: 20, lineJoin: .round)).frame(width: 60, height: 60)
        case "trim":
            Circle().trim(from: 0, to: 0.25).stroke(red, lineWidth: 10).frame(width: 60, height: 60)
        case "trim turned":
            Circle().trim(from: 0, to: 0.6).stroke(red, style: StrokeStyle(lineWidth: 10, lineCap: .round)).rotationEffect(.degrees(-90)).frame(width: 60, height: 60)
        case "trim filled":
            Circle().trim(from: 0, to: 0.5).fill(red).frame(width: 60, height: 60)
        case "trim rectangle":
            Rectangle().trim(from: 0, to: 0.6).stroke(red, lineWidth: 10).frame(width: 60, height: 60)
        case "trim capsule":
            Capsule().trim(from: 0, to: 0.3).stroke(red, lineWidth: 10).frame(width: 80, height: 40)
        case "trim rounded":
            RoundedRectangle(cornerRadius: 20).trim(from: 0, to: 0.3).stroke(red, lineWidth: 10).frame(width: 60, height: 60)
        case "inset":
            Rectangle().inset(by: 10).fill(red).frame(width: 60, height: 60)
        case "inset circle":
            Circle().inset(by: 10).stroke(red, lineWidth: 10).frame(width: 80, height: 80)
        case "background in shape":
            Color.clear.frame(width: 60, height: 60).background(red, in: Circle())
        case "background stroke":
            Color.clear.frame(width: 60, height: 60).background(Circle().stroke(red, lineWidth: 10))
        case "secondary of a color":
            HStack(spacing: 0) { Rectangle().fill(.primary); Rectangle().fill(.secondary); Rectangle().fill(.tertiary); Rectangle().fill(.quaternary) }.foregroundStyle(red)
        case "secondary alone":
            HStack(spacing: 0) { Rectangle().fill(.primary); Rectangle().fill(.secondary); Rectangle().fill(.tertiary); Rectangle().fill(.quaternary) }
        case "styles for each level":
            HStack(spacing: 0) { Rectangle().fill(.primary); Rectangle().fill(.secondary) }.foregroundStyle(red, blue)
        case "tint":
            HStack(spacing: 0) { Rectangle().fill(.tint); Rectangle().fill(Color.accentColor) }.tint(red)
        case "background style":
            Rectangle().fill(.background).frame(width: 60, height: 60).background(red)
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

struct ShapePixels: View {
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
