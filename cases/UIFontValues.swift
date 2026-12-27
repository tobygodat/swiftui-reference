import UIKit

@main @MainActor enum UIFontValues {
    static func show(_ name: String, _ font: UIFont) {
        print(name, font.pointSize, font.fontName, font.familyName, String(format: "%.3f %.3f %.3f", font.lineHeight, font.ascender, font.descender), font.fontDescriptor.symbolicTraits.contains(.traitBold))
    }
    static func main() {
        let styles: [(String, UIFont.TextStyle)] = [("largeTitle", .largeTitle), ("title1", .title1), ("title2", .title2), ("title3", .title3), ("headline", .headline),
            ("subheadline", .subheadline), ("body", .body), ("callout", .callout), ("footnote", .footnote), ("caption1", .caption1), ("caption2", .caption2)]
        for (name, style) in styles { show(name, .preferredFont(forTextStyle: style)) }
        for weight in [UIFont.Weight.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black] {
            show("weight \(weight.rawValue)", .systemFont(ofSize: 17, weight: weight))
        }
        show("system 17", .systemFont(ofSize: 17)); show("bold 20", .boldSystemFont(ofSize: 20)); show("italic 14", .italicSystemFont(ofSize: 14))
        show("mono", .monospacedSystemFont(ofSize: 13, weight: .regular)); show("digits", .monospacedDigitSystemFont(ofSize: 13, weight: .regular))
        show("withSize", UIFont.boldSystemFont(ofSize: 20).withSize(11))
        print("sizes", UIFont.systemFontSize, UIFont.labelFontSize, UIFont.buttonFontSize, UIFont.smallSystemFontSize)
        print("missing", UIFont(name: "No Such Font", size: 12) as Any)
        print("equal", UIFont.systemFont(ofSize: 17) == UIFont.systemFont(ofSize: 17), UIFont.systemFont(ofSize: 17) == UIFont.preferredFont(forTextStyle: .body))
    }
}
