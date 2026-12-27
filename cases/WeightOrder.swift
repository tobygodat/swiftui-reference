import SwiftUI

// Which font weight counts when a text or a view around it gets more than one.
@MainActor enum Printed { static var titles: Set<String> = [] }

/// Prints the size that iOS gives to its child when nobody proposes one.
struct Size: Layout {
    let title: String

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        MainActor.assumeIsolated {
            guard Printed.titles.insert(title).inserted, let view = subviews.first else { return }
            let size = view.sizeThatFits(.unspecified)
            print(title, String(format: "%.2f %.2f", size.width, size.height))
        }
        return CGSize(width: 10, height: 10)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {}
}

struct Texts: View {
    let text = Text("Hamburger windows 1234")
    var body: some View {
        Size(title: "plain") { text }
        Size(title: "thin") { text.fontWeight(.thin) }
        Size(title: "black") { text.fontWeight(.black) }
        Size(title: "bold") { text.bold() }
        Size(title: "text thin, black") { text.fontWeight(.thin).fontWeight(.black) }
        Size(title: "text black, thin") { text.fontWeight(.black).fontWeight(.thin) }
        Size(title: "text bold, thin") { text.bold().fontWeight(.thin) }
        Size(title: "text thin, bold") { text.fontWeight(.thin).bold() }
        Size(title: "text thin, bold false") { text.fontWeight(.thin).bold(false) }
        Size(title: "text black, nil") { text.fontWeight(.black).fontWeight(nil) }
        Size(title: "text font black, thin") { text.font(.system(size: 17, weight: .black)).fontWeight(.thin) }
        Size(title: "text thin, font black") { text.fontWeight(.thin).font(.system(size: 17, weight: .black)) }
        Size(title: "text font black, bold") { text.font(.system(size: 17, weight: .black)).bold() }
    }
}

struct Views: View {
    let text = Text("Hamburger windows 1234")
    var body: some View {
        Size(title: "view thin, black") { HStack { text }.fontWeight(.thin).fontWeight(.black) }
        Size(title: "view black, thin") { HStack { text }.fontWeight(.black).fontWeight(.thin) }
        Size(title: "view bold, thin") { HStack { text }.bold().fontWeight(.thin) }
        Size(title: "view thin, bold") { HStack { text }.fontWeight(.thin).bold() }
        Size(title: "view bold false, bold") { HStack { text }.bold(false).bold() }
        Size(title: "view black, nil") { HStack { text }.fontWeight(.black).fontWeight(nil) }
        Size(title: "text thin in black") { HStack { text.fontWeight(.thin) }.fontWeight(.black) }
        Size(title: "text thin in bold") { HStack { text.fontWeight(.thin) }.bold() }
        Size(title: "text bold in thin") { HStack { text.bold() }.fontWeight(.thin) }
        Size(title: "text nil in thin") { HStack { text.fontWeight(nil) }.fontWeight(.thin) }
        Size(title: "view font black, thin") { HStack { text }.font(.system(size: 17, weight: .black)).fontWeight(.thin) }
        Size(title: "view thin, font black") { HStack { text }.fontWeight(.thin).font(.system(size: 17, weight: .black)) }
        Size(title: "text font black in thin") { HStack { text.font(.system(size: 17, weight: .black)) }.fontWeight(.thin) }
        Size(title: "headline in thin") { HStack { text.font(.headline) }.fontWeight(.thin) }
    }
}

@main struct WeightOrder: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 0) {
                Text("Weights")
                ZStack { Texts(); Views() }.accessibilityHidden(true)
            }
        }
    }
}
