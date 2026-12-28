import UIKit

let categories: [UIContentSizeCategory] = [
    .extraSmall, .small, .medium, .large, .extraLarge, .extraExtraLarge, .extraExtraExtraLarge,
    .accessibilityMedium, .accessibilityLarge, .accessibilityExtraLarge, .accessibilityExtraExtraLarge, .accessibilityExtraExtraExtraLarge]
let styles: [(String, UIFont.TextStyle)] = [
    ("largeTitle", .largeTitle), ("title1", .title1), ("title2", .title2), ("title3", .title3), ("headline", .headline), ("body", .body), ("callout", .callout),
    ("subheadline", .subheadline), ("footnote", .footnote), ("caption1", .caption1), ("caption2", .caption2)]

/// Text sizes, line heights and scaled numbers of UIKit's text styles at each content size.
for category in categories {
    let traits = UITraitCollection(preferredContentSizeCategory: category)
    print("# \(category.rawValue), accessibility \(category.isAccessibilityCategory)")
    for (name, style) in styles {
        let font = UIFont.preferredFont(forTextStyle: style, compatibleWith: traits), metrics = UIFontMetrics(forTextStyle: style)
        print("\(name): size \(font.pointSize), line \(String(format: "%.3f", font.lineHeight)), leading \(String(format: "%.3f", font.leading)), "
            + "10 becomes \(metrics.scaledValue(for: 10, compatibleWith: traits)), 100 becomes \(metrics.scaledValue(for: 100, compatibleWith: traits)), "
            + "17 pt font \(metrics.scaledFont(for: .systemFont(ofSize: 17), compatibleWith: traits).pointSize), "
            + "at most 20 \(metrics.scaledFont(for: .systemFont(ofSize: 17), maximumPointSize: 20, compatibleWith: traits).pointSize)")
    }
}
