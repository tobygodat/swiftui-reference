import SwiftUI

private let story = "The ferry leaves the harbor at a quarter past seven, so please be at the dock before the gates close."
private let advice = "We couldn't reach the server. Check your connection, then pull down to refresh the list."
private let terms = "By tapping Continue you agree to our terms of service and confirm that you've read the privacy policy."
private let hyphens = "A well-known, state-of-the-art follow-up: 2024-2025 budget/plan (draft) for e-mail sign-ups."
private let address = "Read https://example.com/guides/getting-started?step=2 or write to support@example.com first."
private let giant = "Rindfleischetikettierungsgesetz and Donaudampfschifffahrtsgesellschaft are long words."
private let breaks = "First line\nThe second line is quite a bit longer than the first\n\nLast line"
private let short = "Two short words"

struct Block: View {
    let text: String
    let font: Font
    let width: CGFloat
    var body: some View { Text(text).font(font).frame(width: width, alignment: .leading) }
}

/// Where Apple breaks lines, seen only through the width and height of whole paragraphs.
struct TextWraps: View {
    @State private var page = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button("Next page") { page += 1 }
            switch page {
            case 0: paragraphs(.body, 340)
            case 1: paragraphs(.body, 250)
            case 2: paragraphs(.subheadline, 300)
            case 3: paragraphs(.subheadline, 180)
            case 4: paragraphs(.footnote, 220)
            case 5: paragraphs(.caption, 150)
            case 6: paragraphs(.headline, 280)
            case 7: paragraphs(.callout, 320)
            case 8: paragraphs(.system(size: 14), 200)
            case 9: paragraphs(.system(size: 18, weight: .medium), 350)
            case 10: titles
            case 11: heights
            default: edges
            }
        }
    }

    func paragraphs(_ font: Font, _ width: CGFloat) -> some View {
        ForEach([story, advice, terms, hyphens, address, giant, breaks], id: \.self) { Block(text: $0, font: font, width: width) }
    }

    @ViewBuilder var titles: some View {
        Block(text: "Plan your next weekend away", font: .largeTitle, width: 300)
        Block(text: "Everything you need for a quiet morning", font: .title.bold(), width: 320)
        Block(text: "Your subscription renews on 4 August", font: .title2, width: 240)
        Block(text: "Pick up where you left off", font: .title3.weight(.semibold), width: 160)
        Block(text: "Three new songs were added to Road Trip", font: .system(size: 30, weight: .bold), width: 280)
    }

    /// Two lines in every style, so that the second line's height shows.
    @ViewBuilder var heights: some View {
        ForEach([Font.largeTitle, .title, .title2, .title3, .headline, .subheadline, .body, .callout, .footnote, .caption, .caption2], id: \.self) {
            Text("One\nTwo").font($0)
        }
        HStack(spacing: 8) {
            Text("Three\nFour").font(.system(size: 10))
            Text("Five\nSix").font(.system(size: 14))
            Text("Seven\nEight").font(.system(size: 17))
            Text("Nine\nTen").font(.system(size: 24))
            Text("Eleven\nTwelve").font(.system(size: 32))
        }
    }

    @ViewBuilder var edges: some View {
        Block(text: short, font: .body, width: 60)
        Block(text: "Extraordinarily", font: .body, width: 60)
        Block(text: "Two  spaces  and   three   spaces", font: .body, width: 120)
        Block(text: "Ends with spaces    ", font: .body, width: 300)
        Text("Ends with a space ").fixedSize()
        Text(" Starts with one").fixedSize()
        Block(text: "Price: 1,250.00 USD, 50% off", font: .body, width: 90)
        Text("Cut off after a single line because the frame is low").frame(width: 200, height: 24)
        Text("Cut off after a couple of lines, because this frame has no room for a third one").frame(width: 200, height: 50)
        HStack {
            Text("A label that is rather long")
            Text("and a second one beside it")
            Text("OK")
        }
        HStack {
            Text("Name")
            Spacer()
            Text("Alexandra Montgomery-Fitzgerald of Bristol")
        }
    }
}
