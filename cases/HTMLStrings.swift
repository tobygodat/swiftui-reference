import SwiftUI

private let samples = [
    "Plain text", "", "One<p>Two", "<p><p>One<p><p>Two", "<p>One</p><p>Two</p>", "One<br>Two<br/>Three", "a &amp; b &lt;c&gt; &quot;d&quot; &#x27;e&#x27; &#x2F; &#39;f&#39; caf&eacute; &nbsp;x &mdash; y",
    "Go to <a href=\"https:&#x2F;&#x2F;example.com&#x2F;a?b=1&amp;c=2\" rel=\"nofollow\">example.com</a> now", "<i>Slanted</i> and <b>heavy</b> and <code>mono</code>",
    "Before<p><pre><code>let a = 1\n  let b = 2\n</code></pre>\nAfter", "Many   spaces\n and\tlines", "One <!-- hidden --> two", "<ul><li>First<li>Second</ul>End", "<h1>Title</h1>Text", "a < b", "<div>One</div><div>Two</div>",
]

struct HTMLStrings: View {
    @State private var step = 0

    var body: some View {
        VStack {
            Text(step == 0 ? "Start" : "Done")
            Button("Go") {
                for sample in samples { show(sample) }
                step = 1
            }
        }
    }

    private func show(_ html: String) {
        guard let text = try? NSAttributedString(data: Data(html.utf8), options: [
            .documentType: NSAttributedString.DocumentType.html, .characterEncoding: String.Encoding.utf8.rawValue,
        ], documentAttributes: nil) else { return print("failed \(html.debugDescription)") }
        print("html \(html.debugDescription)")
        print("text \(text.string.debugDescription)")
        text.enumerateAttributes(in: NSRange(location: 0, length: text.length)) { attributes, range, _ in
            let font = attributes[.font] as? UIFont
            print("  \(range.location)+\(range.length) \(font?.fontName ?? "-") \(font?.pointSize ?? 0) link \((attributes[.link] as? URL)?.absoluteString ?? "-") underline \(attributes[.underlineStyle] ?? "-")")
        }
        if let swift = try? AttributedString(text, including: \.swiftUI) {
            for run in swift.runs {
                print("  run \(String(swift[run.range].characters).debugDescription) link \(run.link?.absoluteString ?? "-") font \(run.swiftUI.font == nil ? "none" : "some") color \(run.swiftUI.foregroundColor == nil ? "none" : "some") intent \(run.inlinePresentationIntent?.rawValue ?? 0)")
            }
        }
    }
}
