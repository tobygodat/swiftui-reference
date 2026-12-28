import SwiftUI
struct AttributedRuns: View {
    private var styled: AttributedString {
        var text = AttributedString("Call 555 now")
        text.font = .title3
        if let range = text.range(of: "555") {
            text[range].foregroundColor = .red
            text[range].font = .system(size: 30).bold()
            text[range].underlineStyle = .single
            text[range].kern = 2
        }
        var end = AttributedString(" or not")
        end.strikethroughStyle = Text.LineStyle(pattern: .dash, color: .blue)
        text += end
        return text
    }
    private func read(_ source: String, _ syntax: AttributedString.MarkdownParsingOptions.InterpretedSyntax) -> AttributedString {
        (try? AttributedString(markdown: source, options: .init(interpretedSyntax: syntax))) ?? AttributedString(source)
    }
    var body: some View {
        VStack(spacing: 12) {
            Text(styled)
            Text(try! AttributedString(markdown: "Earn **\("5%")** or _less_, `code`, ~~gone~~, [site](https://example.com \"T\")")).font(.callout)
            Text(read("# Head\nOne\ntwo\n\n- item\n- next", .full))
            Text(read("One\n  *two*", .inlineOnly))
            Text(read("One\n  *two*", .inlineOnlyPreservingWhitespace))
            Text(AttributedString())
            Text(read("[a](https://example.com/x)", .full).runs.first?.link?.absoluteString ?? "none")
        }
    }
}
