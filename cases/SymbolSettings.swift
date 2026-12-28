import SwiftUI
import UIKit

/// The size, baseline and rendering of symbols with each kind of `UIImage.SymbolConfiguration`.
struct SymbolSettings: View {
    typealias Setting = UIImage.SymbolConfiguration

    static let settings: [(String, Setting?)] = [
        ("none", nil), ("17", Setting(pointSize: 17)), ("30", Setting(pointSize: 30)), ("30 bold", Setting(pointSize: 30, weight: .bold)),
        ("30 thin", Setting(pointSize: 30, weight: .thin)), ("30 small", Setting(pointSize: 30, weight: .regular, scale: .small)),
        ("30 large", Setting(pointSize: 30, weight: .regular, scale: .large)), ("body", Setting(textStyle: .body)), ("title", Setting(textStyle: .largeTitle)),
        ("title small", Setting(textStyle: .largeTitle, scale: .small)), ("scale large", Setting(scale: .large)), ("weight heavy", Setting(weight: .heavy)),
        ("font 40", Setting(font: .systemFont(ofSize: 40, weight: .semibold))), ("30 then bold", Setting(pointSize: 30).applying(Setting(weight: .bold))),
    ]

    var body: some View {
        VStack(spacing: 10) {
            Text("Symbols").onAppear {
                for symbol in ["star.fill", "chevron.right", "square.and.arrow.up"] {
                    for (name, setting) in Self.settings {
                        guard let image = UIImage(systemName: symbol, withConfiguration: setting) else { print(symbol, name, "nil"); continue }
                        print(symbol, name, image.size.width, image.size.height, "baseline", image.baselineOffsetFromBottom ?? -1, "mode", image.renderingMode.rawValue, image.isSymbolImage)
                    }
                }
                let tinted = UIImage(systemName: "star.fill")!.withTintColor(.red)
                print("tinted", tinted.renderingMode.rawValue, tinted.withTintColor(.red, renderingMode: .alwaysOriginal).renderingMode.rawValue)
            }
            picture("Plain", UIImage(systemName: "star.fill", withConfiguration: Setting(pointSize: 40)))
            picture("Tinted", UIImage(systemName: "star.fill", withConfiguration: Setting(pointSize: 40))?.withTintColor(.red))
            picture("Original", UIImage(systemName: "star.fill", withConfiguration: Setting(pointSize: 40))?.withTintColor(.red, renderingMode: .alwaysOriginal))
            picture("Palette", UIImage(systemName: "star.fill", withConfiguration: Setting(pointSize: 40).applying(Setting(paletteColors: [.green]))))
            picture("Hierarchical", UIImage(systemName: "star.fill", withConfiguration: Setting(pointSize: 40).applying(Setting(hierarchicalColor: .purple))))
        }
    }

    func picture(_ name: String, _ image: UIImage?) -> some View { Image(uiImage: image!).accessibilityLabel(name) }
}
