import SwiftUI

/// How text breaks at each kind of line ending.
struct LineEndings: View {
    private let texts = [
        ("windows", "one\r\ntwo\r\n\r\nthree"), ("unix", "one\ntwo\n\nthree"),
        ("lone return", "one\rtwo"), ("lone newline", "one\ntwo"), ("space", "one two"),
        ("windows at the end", "one\r\n"), ("unix at the end", "one\n"),
        ("line separator", "one\u{2028}two"), ("paragraph separator", "one\u{2029}two"),
    ]
    var body: some View {
        VStack(spacing: 10) {
            ForEach(texts, id: \.0) { name, text in
                Text(text).accessibilityElement().accessibilityLabel(name)
            }
        }
    }
}
