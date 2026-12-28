import SwiftUI

/// Which color a view over or behind another one takes: that of the view it is on, or that of what is around both.
struct LayerColors: View {
    @State private var dark = false

    private func part(_ name: String) -> some View { Rectangle().frame(width: 30, height: 20).accessibilityElement().accessibilityLabel(name) }
    private func bar(_ view: some View) -> some View { view.frame(width: 200, height: 40) }

    var body: some View {
        VStack(spacing: 10) {
            Button("Dark") { dark.toggle() }
            bar(Color.yellow).overlay { part("color") }
            bar(Rectangle().fill(.yellow)).overlay { part("filled") }
            bar(Rectangle().foregroundStyle(.yellow)).overlay { part("style inside") }
            bar(Rectangle().fill(.yellow)).overlay { part("faint").foregroundStyle(.secondary) }
            bar(Rectangle().fill(.yellow)).overlay { part("style outside") }.foregroundStyle(.red)
            Text("Red words").foregroundStyle(.red).frame(width: 200, height: 40, alignment: .leading).overlay { part("over words") }
            Text("Red words").foregroundStyle(.red).frame(width: 200, height: 40, alignment: .leading).background { part("behind words") }
            Text("Plain words").frame(width: 200, height: 40, alignment: .leading).background { part("behind, style outside") }.foregroundStyle(.red)
            bar(Color.yellow).border(.quaternary, width: 20).accessibilityElement().accessibilityLabel("border")
            HStack { bar(Color.yellow).overlay { part("in a red row") } }.foregroundStyle(.red)
            Button {} label: { bar(Color.yellow).overlay { part("in a button") } }.accessibilityElement(children: .contain)
        }
        .preferredColorScheme(dark ? .dark : .light)
    }
}
