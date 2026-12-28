import SwiftUI

let red = Color(red: 1, green: 0, blue: 0)
let green = Color(red: 0, green: 1, blue: 0)
let blue = Color(red: 0, green: 0, blue: 1)
let mixed = Color(red: 0.8, green: 0.4, blue: 0.2)
let names = [
    "multiply",
    "multiply clear",
    "multiply four",
    "saturation 0",
    "saturation 0.5",
    "saturation 2",
    "brightness 0.3",
    "brightness -0.3",
    "contrast 0",
    "contrast 0.5",
    "contrast 2",
    "contrast -1",
    "grayscale 0.5",
    "grayscale 1",
    "hue 90",
    "hue 180",
    "hue -30",
    "invert",
    "invert half clear",
    "brightness half clear",
    "order one",
    "order two",
    "background after",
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
        case "multiply": mixed.frame(width: 60, height: 60).colorMultiply(Color(red: 0.5, green: 1, blue: 0.25))
        case "multiply clear": mixed.frame(width: 60, height: 60).colorMultiply(red.opacity(0.5))
        case "multiply four": Four().colorMultiply(mixed)
        case "saturation 0": Four().saturation(0)
        case "saturation 0.5": Four().saturation(0.5)
        case "saturation 2": Four().saturation(2)
        case "brightness 0.3": Four().brightness(0.3)
        case "brightness -0.3": Four().brightness(-0.3)
        case "contrast 0": Four().contrast(0)
        case "contrast 0.5": Four().contrast(0.5)
        case "contrast 2": Four().contrast(2)
        case "contrast -1": Four().contrast(-1)
        case "grayscale 0.5": Four().grayscale(0.5)
        case "grayscale 1": Four().grayscale(1)
        case "hue 90": Four().hueRotation(.degrees(90))
        case "hue 180": Four().hueRotation(.degrees(180))
        case "hue -30": Four().hueRotation(.degrees(-30))
        case "invert": Four().colorInvert()
        case "invert half clear": mixed.frame(width: 60, height: 60).opacity(0.5).colorInvert()
        case "brightness half clear": mixed.frame(width: 60, height: 60).opacity(0.5).brightness(0.3)
        case "order one": Four().saturation(0).colorMultiply(mixed)
        case "order two": Four().colorMultiply(mixed).saturation(0)
        case "background after": mixed.frame(width: 60, height: 60).brightness(0.3).background(blue.frame(width: 80, height: 20))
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

struct ColorEffectPixels: View {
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
