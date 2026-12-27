import SwiftUI
import UIKit

@MainActor func show(_ name: String, _ color: UIColor) {
    var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
    let ok = color.getRed(&r, green: &g, blue: &b, alpha: &a)
    print(name, ok, [r, g, b, a].map { String(format: "%.3f", $0) }.joined(separator: " "), color.cgColor.numberOfComponents)
}

@main @MainActor enum UIColorBridge {
    static func main() {
        show("red", UIColor(Color.red)); show("primary", UIColor(Color.primary)); show("white", UIColor(Color.white))
        show("clear", UIColor(Color.clear)); show("half blue", UIColor(Color.blue.opacity(0.5)))
        show("rgb", UIColor(Color(red: 0.2, green: 0.4, blue: 0.6))); show("white 0.3", UIColor(Color(white: 0.3)))
        show("round trip", UIColor(Color(uiColor: UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.5))))
        for (name, color) in [("systemBackground", Color(uiColor: .systemBackground)), ("Color(_:)", Color(UIColor.systemIndigo))] {
            for scheme in [ColorScheme.light, .dark] {
                var environment = EnvironmentValues(); environment.colorScheme = scheme
                let c = color.resolve(in: environment)
                print(name, scheme == .light ? "light" : "dark", [c.red, c.green, c.blue, c.opacity].map { String(format: "%.3f", $0) }.joined(separator: " "))
            }
        }
        print("cgColor", Color.red.cgColor == nil, Color(red: 0.2, green: 0.4, blue: 0.6).cgColor?.components ?? [])
    }
}
