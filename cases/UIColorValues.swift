import UIKit

@MainActor func show(_ name: String, _ color: UIColor) {
    for style in [UIUserInterfaceStyle.light, .dark] {
        let c = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
        var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        let ok = c.getRed(&r, green: &g, blue: &b, alpha: &a)
        print(name, style == .light ? "light" : "dark", ok, [r, g, b, a].map { String(format: "%.3f", $0) }.joined(separator: " "))
    }
}

@main @MainActor enum UIColorValues {
    static func main() {
        let named: [(String, UIColor)] = [
            ("label", .label), ("secondaryLabel", .secondaryLabel), ("tertiaryLabel", .tertiaryLabel), ("quaternaryLabel", .quaternaryLabel),
            ("placeholderText", .placeholderText), ("link", .link), ("separator", .separator), ("opaqueSeparator", .opaqueSeparator),
            ("systemBackground", .systemBackground), ("secondarySystemBackground", .secondarySystemBackground),
            ("tertiarySystemBackground", .tertiarySystemBackground), ("systemGroupedBackground", .systemGroupedBackground),
            ("secondarySystemGroupedBackground", .secondarySystemGroupedBackground),
            ("tertiarySystemGroupedBackground", .tertiarySystemGroupedBackground),
            ("systemFill", .systemFill), ("secondarySystemFill", .secondarySystemFill), ("tertiarySystemFill", .tertiarySystemFill),
            ("quaternarySystemFill", .quaternarySystemFill), ("darkText", .darkText), ("lightText", .lightText), ("tintColor", .tintColor),
            ("systemGray", .systemGray), ("systemGray2", .systemGray2), ("systemGray3", .systemGray3), ("systemGray4", .systemGray4),
            ("systemGray5", .systemGray5), ("systemGray6", .systemGray6), ("systemRed", .systemRed), ("systemOrange", .systemOrange),
            ("systemYellow", .systemYellow), ("systemGreen", .systemGreen), ("systemMint", .systemMint), ("systemTeal", .systemTeal),
            ("systemCyan", .systemCyan), ("systemBlue", .systemBlue), ("systemIndigo", .systemIndigo), ("systemPurple", .systemPurple),
            ("systemPink", .systemPink), ("systemBrown", .systemBrown),
            ("black", .black), ("darkGray", .darkGray), ("lightGray", .lightGray), ("white", .white), ("gray", .gray), ("red", .red),
            ("green", .green), ("blue", .blue), ("cyan", .cyan), ("yellow", .yellow), ("magenta", .magenta), ("orange", .orange),
            ("purple", .purple), ("brown", .brown), ("clear", .clear),
        ]
        for (name, color) in named { show(name, color) }
        show("dynamic", UIColor { $0.userInterfaceStyle == .dark ? .white : .black })
        show("half red", .systemRed.withAlphaComponent(0.5))
        show("half secondaryLabel", .secondaryLabel.withAlphaComponent(0.5))
        show("out of range", UIColor(red: 1.4, green: -0.2, blue: 0.6, alpha: 1))
        show("hsb", UIColor(hue: 0.6, saturation: 0.5, brightness: 0.8, alpha: 0.7))
        show("p3", UIColor(displayP3Red: 1, green: 0.2, blue: 0.2, alpha: 1))
        let color = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.5)
        var (h, s, v, a, w): (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0, 0)
        print("getHue", color.getHue(&h, saturation: &s, brightness: &v, alpha: &a), [h, s, v, a].map { String(format: "%.3f", $0) })
        print("getWhite", UIColor(white: 0.3, alpha: 0.4).getWhite(&w, alpha: &a), String(format: "%.3f %.3f", w, a))
        print("rgb getWhite", color.getWhite(&w, alpha: &a))
        print("components rgb", color.cgColor.components ?? [], color.cgColor.numberOfComponents, color.cgColor.alpha)
        print("components white", UIColor(white: 0.3, alpha: 1).cgColor.components ?? [], UIColor.black.cgColor.components ?? [])
        print("equal", UIColor.red == UIColor(red: 1, green: 0, blue: 0, alpha: 1), UIColor.systemRed == UIColor.systemRed, UIColor.white == UIColor(red: 1, green: 1, blue: 1, alpha: 1))
        print("description", color, UIColor(white: 0.3, alpha: 1), UIColor.black)
        print("missing name", UIColor(named: "no such color") as Any)
    }
}
