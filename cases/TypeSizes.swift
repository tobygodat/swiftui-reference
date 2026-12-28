import SwiftUI

struct Metrics: View {
    @ScaledMetric private var body100 = 100.0
    @ScaledMetric(relativeTo: .largeTitle) private var large100 = 100.0
    @ScaledMetric(relativeTo: .caption2) private var caption100 = 100.0
    @ScaledMetric private var ten = 10.0
    @Environment(\.dynamicTypeSize) private var size
    var body: some View {
        Text(verbatim: "scaled \(body100) \(large100) \(caption100) \(ten) \(size) \(size.isAccessibilitySize)")
            .font(.system(size: 9))
    }
}

/// Text frames and scaled numbers at each of the twelve text sizes.
struct TypeSizes: View {
    @State private var at = 0
    private let sizes = Array(DynamicTypeSize.allCases)
    private let styles: [(String, Font)] = [
        ("largeTitle", .largeTitle), ("title", .title), ("title2", .title2), ("title3", .title3), ("headline", .headline), ("body", .body),
        ("callout", .callout), ("subheadline", .subheadline), ("footnote", .footnote), ("caption", .caption), ("caption2", .caption2),
        ("system 17", .system(size: 17)), ("custom 17", .custom("Courier", size: 17)), ("custom fixed", .custom("Courier", fixedSize: 17)),
        ("custom title", .custom("Courier", size: 17, relativeTo: .largeTitle)),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button("Next") { at = min(at + 1, sizes.count - 1) }.dynamicTypeSize(.large)
            Group {
                Metrics()
                ScrollView { VStack(alignment: .leading, spacing: 0) { ForEach(styles, id: \.0) { name, font in Text(name).font(font).fixedSize() } } }
            }
            .environment(\.dynamicTypeSize, sizes[at])
        }
    }
}
