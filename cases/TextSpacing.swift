import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct TextSpacing: View {
    @State private var page = 0
    private let long = "One two three four five six seven eight nine ten"
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Text("Spaced").background(Box("a none"))
                Text("Spaced").tracking(4).background(Box("b tracking"))
                Text("Spaced").kerning(4).background(Box("c kerning"))
                Text("Spaced").tracking(4).kerning(10).background(Box("d both"))
                Text("Spaced").tracking(-1).background(Box("e tight"))
                VStack { Text("Spaced").background(Box("f inherited")) }.tracking(4)
                Text("office").tracking(2).background(Box("g ligature"))
                Text("111").background(Box("h ones")); Text("888").background(Box("i eights"))
                Text("111").monospacedDigit().background(Box("j even ones")); Text("888").monospacedDigit().background(Box("k even eights"))
                Text("11:11 ab").font(.title.monospacedDigit()).background(Box("l font even"))
                Text("iiWW").monospaced().background(Box("m monospaced"))
                Text("Up").baselineOffset(8).background(Box("n raised")); Text("Down").baselineOffset(-8).background(Box("o lowered"))
            case 1:
                Text(long).lineLimit(1).truncationMode(.head).frame(width: 150).background(Box("a head"))
                Text(long).lineLimit(1).truncationMode(.middle).frame(width: 150).background(Box("b middle"))
                Text(long).lineLimit(1).truncationMode(.tail).frame(width: 150).background(Box("c tail"))
                Text(long).lineLimit(1).allowsTightening(true).frame(width: 150).background(Box("d tightening"))
                Text(long).lineLimit(1).frame(width: 150).fixedSize().background(Box("e fixed after"))
                Text(long).multilineTextAlignment(.trailing).frame(width: 150).background(Box("f trailing"))
            default:
                Image(systemName: "star").imageScale(.small).background(Box("a small"))
                Image(systemName: "star").imageScale(.medium).background(Box("b medium"))
                Image(systemName: "star").imageScale(.large).background(Box("c large"))
                Image(systemName: "star").background(Box("d default"))
                Image(systemName: "star").font(.title).imageScale(.large).background(Box("e title large"))
                Label("Label", systemImage: "star").imageScale(.large).background(Box("f label large"))
                Button("Buy", systemImage: "cart") {}.imageScale(.small).background(Box("g button small"))
            }
        }
    }
}
