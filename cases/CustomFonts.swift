import SwiftUI
import UIKit

private let files = ["Lato-Regular", "Lato-Bold", "InstrumentSerif-Regular"]
private let sentence = "The quick brown fox jumps over the lazy dog while seven wizards pack my box with jugs."

/// Fonts that the app brings along: CustomFonts.files names the open fonts that are put into it.
struct CustomFonts: View {
    @State private var page = 0

    var body: some View {
        VStack(spacing: 10) {
            Button("Next") { page += 1 }
            switch page {
            case 0: sizes("Lato-Regular")
            case 1: sizes("Lato-Bold")
            case 2: sizes("InstrumentSerif-Regular")
            case 3:
                ForEach(files, id: \.self) { file in
                    paragraph(file).named("paragraph \(file)")
                    paragraph(file).lineSpacing(6).named("spaced \(file)")
                }
            case 4:
                ForEach(files, id: \.self) { file in
                    HStack(alignment: .firstTextBaseline) {
                        Text("Custom").font(.custom(file, size: 30)).named("custom \(file)")
                        Text("Body").named("body beside \(file)")
                    }
                    HStack(alignment: .lastTextBaseline) {
                        Text("Two\nlines").font(.custom(file, size: 24)).named("two lines \(file)")
                        Text("Body").named("last body beside \(file)")
                    }
                }
            case 5:
                ForEach(["Lato-Regular", "Lato Regular", "Lato", "Lato-Bold", "Lato Bold", "lato-regular", "InstrumentSerif-Regular",
                         "Instrument Serif Regular", "Instrument Serif", "NoSuchFont"], id: \.self) { name in
                    Text("Hamburgefonstiv").font(.custom(name, size: 24)).named("name \(name)")
                }
                Text("Hamburgefonstiv").font(.system(size: 24)).named("system 24")
            case 6:
                ForEach(["Lato-Regular", "Lato", "InstrumentSerif-Regular"], id: \.self) { name in
                    ForEach(styles.indices, id: \.self) { index in
                        styles[index].1(name).named("\(styles[index].0) \(name)")
                    }
                }
            case 7:
                ForEach(files, id: \.self) { file in
                    Text("Hamburgefonstiv").font(.custom(file, size: 20)).named("size \(file)")
                    Text("Hamburgefonstiv").font(.custom(file, fixedSize: 20)).named("fixed \(file)")
                    Text("Hamburgefonstiv").font(.custom(file, size: 20, relativeTo: .title)).named("relative \(file)")
                }
            default:
                ForEach(files, id: \.self) { file in
                    VStack {
                        Text("Custom").font(.custom(file, size: 24)).named("above body \(file)")
                        Text("Body").named("body between \(file)")
                        Text("Custom").font(.custom(file, size: 24)).named("below body \(file)")
                        Text("Custom").font(.custom(file, size: 24)).named("below custom \(file)")
                    }
                }
            }
        }
        .onAppear {
            for file in files {
                guard let font = UIFont(name: file, size: 100) else { print(file, "is missing"); continue }
                print(file, "at 100:", [font.ascender, font.descender, font.leading, font.lineHeight, font.capHeight, font.xHeight]
                    .map { String(format: "%.2f", $0) }.joined(separator: " "))
            }
            for name in ["Lato-Regular", "Lato", "InstrumentSerif-Regular"] {
                let plain = drawing(styles[0].1(name))
                for (style, text) in styles.dropFirst() {
                    let other = drawing(text(name))
                    print(name, style, other == plain ? "draws the same as plain" : "draws differently, ink \(ink(other)) against \(ink(plain))")
                }
            }
        }
    }

    private let styles: [(String, (String) -> Text)] = [
        ("plain", { Text("Hamburgefonstiv").font(.custom($0, size: 24)) }),
        ("bold", { Text("Hamburgefonstiv").font(.custom($0, size: 24)).bold() }),
        ("weight bold", { Text("Hamburgefonstiv").font(.custom($0, size: 24)).fontWeight(.bold) }),
        ("font weight bold", { Text("Hamburgefonstiv").font(.custom($0, size: 24).weight(.bold)) }),
        ("italic", { Text("Hamburgefonstiv").font(.custom($0, size: 24)).italic() }),
    ]

    private func sizes(_ file: String) -> some View {
        ForEach([12.0, 17, 24, 40], id: \.self) { size in
            Text("Hamburgefonstiv 0123").font(.custom(file, size: size)).fixedSize().named("\(file) \(Int(size)) letters")
            Text("AVATAR To Wa").font(.custom(file, size: size)).fixedSize().named("\(file) \(Int(size)) kerning")
        }
    }

    private func paragraph(_ file: String) -> some View {
        Text(sentence).font(.custom(file, size: 17)).frame(width: 200, alignment: .leading)
    }

    private func drawing(_ text: Text) -> [UInt8] {
        guard let image = ImageRenderer(content: text.fixedSize().padding(10)).cgImage else { return [] }
        var bytes = [UInt8](repeating: 0, count: image.width * image.height)
        bytes.withUnsafeMutableBytes { buffer in
            CGContext(data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width,
                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)!
                .draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        }
        return bytes
    }

    private func ink(_ bytes: [UInt8]) -> Int { bytes.reduce(0) { $0 + Int($1) } / 255 }
}

private extension View {
    func named(_ name: String) -> some View { accessibilityElement().accessibilityLabel(name) }
}
