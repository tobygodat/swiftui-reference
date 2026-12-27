import SwiftUI

// How the frame of a symbol follows the font's size and weight and the image scale.
let samples = ["star.fill", "plus", "chevron.right", "circle", "square", "heart", "person.2.fill", "cloud.sun.fill", "list.bullet",
               "square.and.arrow.up", "ellipsis", "checkmark.circle.fill", "mic", "arrow.up.arrow.down"]

@MainActor enum Printed { static var titles: Set<String> = [] }

/// Prints the size that iOS gives to each child when nobody proposes one.
struct Sizes: Layout {
    let title: String
    let names: [String]

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        MainActor.assumeIsolated {
            guard Printed.titles.insert(title).inserted else { return }
            for (name, view) in zip(names, subviews) {
                let size = view.sizeThatFits(.unspecified)
                print(title, name, String(format: "%.2f %.2f", size.width, size.height))
            }
        }
        return CGSize(width: 10, height: 10)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {}
}

extension Sizes where Self: Layout {
    @MainActor static func show(_ title: String, _ change: @escaping (Image) -> some View) -> some View {
        Sizes(title: title, names: samples) { ForEach(samples, id: \.self) { change(Image(systemName: $0)) } }
    }
}

struct FontSizes: View {
    let sizes: [CGFloat] = [8, 11, 12, 13, 15, 16, 17, 20, 22, 24, 28, 34, 40, 48, 60, 80, 100, 200]
    var body: some View {
        ForEach(sizes, id: \.self) { size in Sizes.show("size\(Int(size))") { $0.font(.system(size: size)) } }
    }
}

struct Weights: View {
    let weights: [(String, Font.Weight)] = [
        ("ultraLight", .ultraLight), ("thin", .thin), ("light", .light), ("regular", .regular), ("medium", .medium),
        ("semibold", .semibold), ("bold", .bold), ("heavy", .heavy), ("black", .black),
    ]
    var body: some View {
        ForEach(weights, id: \.0) { name, weight in
            Sizes.show("\(name)17") { $0.font(.system(size: 17, weight: weight)) }
            Sizes.show("\(name)60") { $0.font(.system(size: 60, weight: weight)) }
        }
        Sizes.show("fontWeight bold") { $0.fontWeight(.bold) }
        Sizes.show("bold()") { $0.bold() }
        Sizes.show("body.bold()") { $0.font(.body.bold()) }
    }
}

struct Styles: View {
    let styles: [(String, Font)] = [
        ("largeTitle", .largeTitle), ("title", .title), ("title2", .title2), ("title3", .title3), ("headline", .headline),
        ("subheadline", .subheadline), ("body", .body), ("callout", .callout), ("footnote", .footnote), ("caption", .caption),
        ("caption2", .caption2),
    ]
    var body: some View {
        ForEach(styles, id: \.0) { name, font in Sizes.show(name) { $0.font(font) } }
        Sizes.show("custom") { $0.font(.custom("Georgia", size: 17)) }
        Sizes.show("rounded") { $0.font(.system(size: 17, design: .rounded)) }
    }
}

struct Scales: View {
    let scales: [(String, Image.Scale)] = [("small", .small), ("medium", .medium), ("large", .large)]
    var body: some View {
        ForEach(scales, id: \.0) { name, scale in
            Sizes.show("\(name) body") { $0.imageScale(scale) }
            Sizes.show("\(name) 40") { $0.font(.system(size: 40)).imageScale(scale) }
        }
        Sizes.show("variant fill") { $0.symbolVariant(.fill) }
        Sizes.show("variant circle") { $0.symbolVariant(.circle) }
        Sizes.show("variant circle.fill") { $0.symbolVariant(.circle.fill) }
        Sizes.show("variant slash") { $0.symbolVariant(.slash) }
        Sizes.show("resizable") { $0.resizable() }
        Sizes.show("resizable 60") { $0.resizable().font(.system(size: 60)) }
        Sizes.show("fit in 40 by 40") { $0.resizable().scaledToFit().frame(width: 40, height: 40).fixedSize() }
        Sizes.show("fit in width 40") { $0.resizable().scaledToFit().frame(width: 40) }
        Sizes.show("fill in width 40") { $0.resizable().scaledToFill().frame(width: 40) }
        Sizes.show("frame width 40") { $0.frame(width: 40) }
    }
}

@main struct SymbolScales: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 0) {
                Text("Scales")
                ZStack { FontSizes(); Weights(); Styles(); Scales() }.accessibilityHidden(true)
            }
        }
    }
}
