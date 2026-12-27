import SwiftUI

func show(_ name: String, _ color: Color) {
    for scheme in [ColorScheme.light, .dark] {
        var environment = EnvironmentValues()
        environment.colorScheme = scheme
        let c = color.resolve(in: environment)
        print(name, scheme == .light ? "light" : "dark",
              [c.red, c.green, c.blue, c.opacity].map { String(format: "%.3f", $0) }.joined(separator: " "))
    }
}

@main enum ColorValues {
    static func main() {
        let named: [(String, Color)] = [
            ("primary", .primary), ("secondary", .secondary), ("accentColor", .accentColor), ("clear", .clear), ("white", .white),
            ("black", .black), ("gray", .gray), ("red", .red), ("orange", .orange), ("yellow", .yellow), ("green", .green),
            ("mint", .mint), ("teal", .teal), ("cyan", .cyan), ("blue", .blue), ("indigo", .indigo), ("purple", .purple),
            ("pink", .pink), ("brown", .brown),
        ]
        for (name, color) in named { show(name, color) }
        show("rgb", Color(red: 0.2, green: 0.4, blue: 0.6))
        show("rgb opacity", Color(red: 0.2, green: 0.4, blue: 0.6, opacity: 0.5))
        show("rgb out of range", Color(red: 1.4, green: -0.2, blue: 0.6))
        show("displayP3", Color(.displayP3, red: 1, green: 0.2, blue: 0.2))
        show("sRGBLinear", Color(.sRGBLinear, red: 0.5, green: 0.5, blue: 0.5))
        show("white 0.3", Color(white: 0.3))
        show("white 0.3 opacity 0.4", Color(white: 0.3, opacity: 0.4))
        show("hsb", Color(hue: 0.6, saturation: 0.5, brightness: 0.8))
        show("hsb hue 1", Color(hue: 1, saturation: 1, brightness: 1))
        show("hsb opacity", Color(hue: 0.1, saturation: 0.9, brightness: 0.7, opacity: 0.3))
        show("red opacity", .red.opacity(0.5))
        show("nested opacity", .red.opacity(0.5).opacity(0.5))
        show("secondary opacity", .secondary.opacity(0.5))
        print("equal", Color.red == Color.red, Color(red: 0.2, green: 0.4, blue: 0.6) == Color(red: 0.2, green: 0.4, blue: 0.6))
    }
}
