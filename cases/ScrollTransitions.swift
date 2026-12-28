import SwiftUI

struct Mark: View {
    let name: String
    var body: some View { Rectangle().fill(.orange).accessibilityElement().accessibilityLabel(name) }
}

struct Transitions: View {
    @State private var page = 0
    let names = ["plain", "animated", "identity", "visible half", "stacked bars", "across", "sides differ"]

    var body: some View {
        VStack(spacing: 0) {
            Button("Next \(names[page])") { page += 1 }.frame(height: 40)
            screen
        }
    }

    @ViewBuilder private var screen: some View {
        switch names[page] {
        case "plain":
            column { $0.scrollTransition { content, phase in
                content.offset(x: phase.value * 100).scaleEffect(phase.isIdentity ? 1 : 0.5)
            } }
        case "animated":
            column { $0.scrollTransition(.animated) { content, phase in content.offset(x: phase.value * 100) } }
        case "identity":
            column { $0.scrollTransition(.identity) { content, phase in content.offset(x: phase.value * 100) } }
        case "visible half":
            column { $0.scrollTransition(.interactive.threshold(.visible(0.5))) { content, phase in content.offset(x: phase.value * 100) } }
        case "stacked bars":
            column { $0.scrollTransition { content, phase in content.offset(x: phase.value * 100) } }
                .safeAreaInset(edge: .bottom, spacing: 0) { Mark(name: "bar").frame(height: 100) }
        case "across":
            ScrollView(.horizontal) {
                HStack(spacing: 10) {
                    ForEach(0..<8) { row in
                        Mark(name: "card \(row)").frame(width: 120, height: 100)
                            .scrollTransition { content, phase in content.offset(y: phase.value * 50) }
                    }
                }
            }
        default:
            column { $0.scrollTransition(topLeading: .identity, bottomTrailing: .interactive) { content, phase in content.offset(x: phase.value * 100) } }
        }
    }

    private func column(@ViewBuilder _ change: @escaping (AnyView) -> some View) -> some View {
        ScrollView {
            VStack(spacing: 10) { ForEach(0..<12) { row in change(AnyView(Mark(name: "row \(row)").frame(width: 200, height: 100))) } }
        }
    }
}
