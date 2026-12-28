import SwiftUI
import UIKit

private struct Shown: UIViewRepresentable {
    let name: String
    let image: UIImage
    var preferred: UIImage.SymbolConfiguration?
    func makeUIView(context: Context) -> UIImageView {
        let view = UIImageView(image: image)
        view.preferredSymbolConfiguration = preferred
        view.isAccessibilityElement = true
        view.accessibilityLabel = name
        view.tintColor = .systemPurple
        print(name, "own size", view.intrinsicContentSize.width, view.intrinsicContentSize.height)
        return view
    }
    func updateUIView(_ view: UIImageView, context: Context) {}
}

/// Which size and color win when a symbol has a configuration and SwiftUI or a `UIImageView` asks for another.
struct SymbolWins: View {
    typealias Setting = UIImage.SymbolConfiguration
    static let bare = UIImage(systemName: "star.fill")!
    static let large = UIImage(systemName: "star.fill", withConfiguration: Setting(pointSize: 40))!
    static let square = UIGraphicsImageRenderer(size: CGSize(width: 30, height: 30)).image { UIColor.blue.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 30, height: 30)) }
    static let modes: [(String, UIImage.RenderingMode)] = [("automatic", .automatic), ("original", .alwaysOriginal), ("template", .alwaysTemplate)]
    @State private var page = 0

    var body: some View {
        VStack(spacing: 12) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Image(uiImage: Self.large).accessibilityLabel("Large in caption").font(.caption).foregroundStyle(.green)
                Image(uiImage: Self.bare).accessibilityLabel("Bare in title").font(.title).foregroundStyle(.green)
                Image(uiImage: Self.bare).accessibilityLabel("Bare")
                Image(systemName: "star.fill").accessibilityLabel("Named in title").font(.title)
                Shown(name: "Own and preferred", image: Self.large, preferred: Setting(pointSize: 20, weight: .bold, scale: .large)).fixedSize()
                Shown(name: "Preferred only", image: Self.bare, preferred: Setting(pointSize: 20, weight: .bold, scale: .large)).fixedSize()
                Shown(name: "Weight and size", image: UIImage(systemName: "star.fill", withConfiguration: Setting(weight: .black))!, preferred: Setting(pointSize: 40)).fixedSize()
            case 1:
                ForEach(Self.modes, id: \.0) { name, mode in
                    Image(uiImage: Self.large.withTintColor(.red, renderingMode: mode)).accessibilityLabel("Symbol \(name)").foregroundStyle(.green)
                    Image(uiImage: Self.square.withTintColor(.red, renderingMode: mode)).accessibilityLabel("Square \(name)").foregroundStyle(.green)
                }
            default:
                ForEach(Self.modes, id: \.0) { name, mode in
                    Shown(name: "Symbol \(name)", image: Self.large.withTintColor(.red, renderingMode: mode)).fixedSize()
                    Shown(name: "Square \(name)", image: Self.square.withTintColor(.red, renderingMode: mode)).fixedSize()
                }
            }
        }
    }
}
