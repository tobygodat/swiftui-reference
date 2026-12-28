import SwiftUI
import UIKit

/// The size of attributed text with each paragraph setting and with a picture in it, in a width of 200.
struct TextPieces: View {
    static let words = "Several words that need more than one line\nand a second paragraph"

    static func styled(_ change: (NSMutableParagraphStyle) -> Void) -> NSAttributedString {
        let style = NSMutableParagraphStyle()
        change(style)
        return NSAttributedString(string: words, attributes: [.font: UIFont.systemFont(ofSize: 17), .paragraphStyle: style])
    }

    static func attached(_ bounds: CGRect?) -> NSAttributedString {
        let piece = NSTextAttachment()
        piece.image = UIGraphicsImageRenderer(size: CGSize(width: 30, height: 40)).image { UIColor.red.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 30, height: 40)) }
        if let bounds { piece.bounds = bounds }
        let text = NSMutableAttributedString(string: "a ", attributes: [.font: UIFont.systemFont(ofSize: 17)])
        text.append(NSAttributedString(attachment: piece))
        text.append(NSAttributedString(string: " b", attributes: [.font: UIFont.systemFont(ofSize: 17)]))
        return text
    }

    static var texts: [(String, NSAttributedString)] {
        [
            ("plain", styled { _ in }), ("line spacing 10", styled { $0.lineSpacing = 10 }), ("paragraph spacing 10", styled { $0.paragraphSpacing = 10 }),
            ("spacing before 10", styled { $0.paragraphSpacingBefore = 10 }), ("multiple 1.5", styled { $0.lineHeightMultiple = 1.5 }),
            ("minimum 30", styled { $0.minimumLineHeight = 30 }), ("maximum 15", styled { $0.maximumLineHeight = 15 }),
            ("first line 40", styled { $0.firstLineHeadIndent = 40 }), ("head 40", styled { $0.headIndent = 40 }), ("tail -40", styled { $0.tailIndent = -40 }),
            ("cut", styled { $0.lineBreakMode = .byTruncatingTail }), ("letters", styled { $0.lineBreakMode = .byCharWrapping }),
            ("picture", attached(nil)), ("picture 20", attached(CGRect(x: 0, y: 0, width: 20, height: 20))), ("picture lower", attached(CGRect(x: 0, y: -10, width: 20, height: 20))),
        ]
    }

    var body: some View {
        Text("Texts").onAppear {
            for (name, text) in Self.texts {
                let box = text.boundingRect(with: CGSize(width: 200, height: 1000), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
                let label = UILabel()
                label.numberOfLines = 0
                label.attributedText = text
                let size = label.sizeThatFits(CGSize(width: 200, height: 1000))
                print(name, "box", box.minX, box.minY, box.width, box.height, "label", size.width, size.height)
            }
        }
    }
}
