import SwiftUI

let red = Color(red: 1, green: 0, blue: 0)
let green = Color(red: 0, green: 1, blue: 0)
let blue = Color(red: 0, green: 0, blue: 1)
let mixed = Color(red: 0.8, green: 0.4, blue: 0.2)
let names = [
    "x 45",
    "x 180",
    "y 45",
    "y 180",
    "z 45",
    "z 180",
    "slanted 45",
    "slanted 180",
    "y 90",
    "flat y 60",
    "strong y 60",
    "anchor",
    "anchor z",
    "anchor z near",
    "no axis",
    "wide x 60",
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
        case "x 45": Four().rotation3DEffect(.degrees(45), axis: (x: 1, y: 0, z: 0))
        case "x 180": Four().rotation3DEffect(.degrees(180), axis: (x: 1, y: 0, z: 0))
        case "y 45": Four().rotation3DEffect(.degrees(45), axis: (x: 0, y: 1, z: 0))
        case "y 180": Four().rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        case "z 45": Four().rotation3DEffect(.degrees(45), axis: (x: 0, y: 0, z: 1))
        case "z 180": Four().rotation3DEffect(.degrees(180), axis: (x: 0, y: 0, z: 1))
        case "slanted 45": Four().rotation3DEffect(.degrees(45), axis: (x: 1, y: 1, z: 0))
        case "slanted 180": Four().rotation3DEffect(.degrees(180), axis: (x: 1, y: 1, z: 0))
        case "y 90": Four().rotation3DEffect(.degrees(90), axis: (x: 0, y: 1, z: 0))
        case "flat y 60": Four().rotation3DEffect(.degrees(60), axis: (x: 0, y: 1, z: 0), perspective: 0)
        case "strong y 60": Four().rotation3DEffect(.degrees(60), axis: (x: 0, y: 1, z: 0), perspective: 2)
        case "anchor": Four().rotation3DEffect(.degrees(60), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: 0.5)
        case "anchor z": Four().rotation3DEffect(.degrees(60), axis: (x: 0, y: 1, z: 0), anchorZ: 20, perspective: 0)
        case "anchor z near": Four().rotation3DEffect(.degrees(60), axis: (x: 0, y: 1, z: 0), anchorZ: 20, perspective: 1)
        case "no axis": Four().rotation3DEffect(.degrees(60), axis: (x: 0, y: 0, z: 0))
        case "wide x 60": mixed.frame(width: 80, height: 30).rotation3DEffect(.degrees(60), axis: (x: 1, y: 0, z: 0))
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

struct TurnPixels: View {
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
