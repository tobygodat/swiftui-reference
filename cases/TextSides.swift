import SwiftUI

let names = ["alone", "leading", "center", "trailing", "trailing in a wide frame", "center in a wide frame", "inner wins", "stack",
             "stack alignment", "wrapped", "wrapped trailing"]

struct Sample: View {
    let name: String
    let text = "MMMMMMMM\nMM\nMMMM"
    var body: some View {
        switch name {
        case "alone": Text(text)
        case "leading": Text(text).multilineTextAlignment(.leading)
        case "center": Text(text).multilineTextAlignment(.center)
        case "trailing": Text(text).multilineTextAlignment(.trailing)
        case "trailing in a wide frame": Text(text).multilineTextAlignment(.trailing).frame(width: 190)
        case "center in a wide frame": Text(text).frame(width: 190, alignment: .leading).multilineTextAlignment(.center)
        case "inner wins": Text(text).multilineTextAlignment(.trailing).multilineTextAlignment(.center)
        case "stack": VStack { Text(text) }.multilineTextAlignment(.trailing)
        case "stack alignment": VStack(alignment: .trailing) { Text(text); Text("M") }
        case "wrapped": Text("MMMM MM MMMMMM MM").frame(width: 90)
        case "wrapped trailing": Text("MMMM MM MMMMMM MM").multilineTextAlignment(.trailing).frame(width: 90)
        default: Color.clear
        }
    }
}

extension Sample {
    /// Which side each line of text touches, compared with the widest line. Reads no glyph, only where ink starts and ends.
    func sides(tries: Int = 5) -> [String] {
        let renderer = ImageRenderer(content: font(.system(size: 14)).foregroundStyle(.black).frame(width: 200, height: 100)
            .background(Color(red: 1, green: 1, blue: 1)))
        renderer.scale = 1
        guard let image = renderer.cgImage else { return ["no image"] }
        var bytes = [UInt8](repeating: 0, count: 80_000)
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        bytes.withUnsafeMutableBytes { buffer in
            let context = CGContext(data: buffer.baseAddress, width: 200, height: 100, bitsPerComponent: 8, bytesPerRow: 800,
                                    space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image, in: CGRect(x: 0, y: 0, width: 200, height: 100))
        }
        if tries > 1, stride(from: 3, to: bytes.count, by: 4).contains(where: { bytes[$0] != 255 }) {
            return sides(tries: tries - 1)  // the background is opaque, so a clear pixel means that nothing was drawn
        }
        var lines: [(first: Int, last: Int)] = [], inside = false
        for y in 0..<100 {
            let ink = (0..<200).filter { bytes[(y * 200 + $0) * 4] < 160 }
            guard let first = ink.first, let last = ink.last else { inside = false; continue }
            if inside { lines[lines.count - 1] = (min(lines.last!.first, first), max(lines.last!.last, last)) }
            else { lines.append((first, last)) }
            inside = true
        }
        let left = lines.map(\.first).min() ?? 0, right = lines.map(\.last).max() ?? 0
        return lines.map { line in
            let (before, after) = (line.first - left, right - line.last)
            if before <= 2, after <= 2 { return "full" }
            return before <= 2 ? "leading" : after <= 2 ? "trailing" : abs(before - after) <= 3 ? "center" : "between"
        }
    }
}

struct TextSides: View {
    var body: some View {
        Text("sides").onAppear { for name in names { print(name + ": " + Sample(name: name).sides().joined(separator: " ")) } }
    }
}
