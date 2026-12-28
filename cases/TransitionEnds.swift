import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct TransitionEnds: View {
    @State private var shown = false
    @State private var number = 1
    var body: some View {
        VStack(spacing: 20) {
            Button("Show") { withAnimation(.linear(duration: 0.2)) { shown.toggle() } completion: { print("done, shown \(shown)") } }
            Button("Count") { withAnimation(.linear(duration: 0.2)) { number += 9 } }
            Text("\(number)").contentTransition(.numericText()).background(Box("number"))
            Text("\(number)").contentTransition(.numericText(value: Double(number))).background(Box("number value"))
            Text(number > 5 ? "Long words" : "Short").contentTransition(.opacity).background(Box("fade"))
            Text(number > 5 ? "Long words" : "Short").contentTransition(.interpolate).background(Box("interpolate"))
            Image(systemName: number > 5 ? "heart" : "star").contentTransition(.symbolEffect(.replace)).background(Box("symbol"))
            if shown {
                part("move").transition(AnyTransition.move(edge: .bottom).combined(with: .opacity))
                part("asymmetric").transition(.asymmetric(insertion: .opacity, removal: .move(edge: .leading)))
                part("scale").transition(.opacity.combined(with: .scale(scale: 0.5, anchor: .top)))
                part("offset").transition(.opacity.combined(with: .offset(y: 30)))
                part("push").transition(.push(from: .trailing))
                part("identity").transition(.identity)
            }
        }
    }
    private func part(_ name: String) -> some View {
        Box(name).frame(width: 100, height: 20).onAppear { print("\(name) appears") }.onDisappear { print("\(name) goes") }
    }
}
