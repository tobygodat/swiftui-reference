import SwiftUI

struct FontStyles: View {
    private let styles: [(String, Font)] = [
        ("largeTitle", .largeTitle), ("title", .title), ("title2", .title2), ("title3", .title3), ("headline", .headline),
        ("subheadline", .subheadline), ("body", .body), ("callout", .callout), ("footnote", .footnote), ("caption", .caption),
        ("caption2", .caption2), ("system 10", .system(size: 10)), ("system 15", .system(size: 15)), ("system 20", .system(size: 20)), ("system 40", .system(size: 40)),
        ("rounded body", .system(.body, design: .rounded)), ("mono body", .system(.body, design: .monospaced)),
        ("missing custom 20", .custom("NoSuchFont", size: 20)),
    ]
    var body: some View {
        VStack(spacing: 0) {
            ForEach(styles, id: \.0) { name, font in Text(name).font(font) }
            Text("inner").font(.caption).font(.largeTitle)
            VStack { Text("inherits"); Text("own").font(.body) }.font(.title)
        }
    }
}
