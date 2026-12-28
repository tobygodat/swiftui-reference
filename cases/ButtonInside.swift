import SwiftUI

/// What a finger reaches on a card that is itself a link or a button and has another control in its label.
struct ButtonInside: View {
    @State private var kind = ""
    @State private var path: [Int] = []
    @State private var isOn = false
    @State private var card = CGRect.zero
    private let kinds = ["link plain", "link", "row", "button", "toggle", "text"]

    var body: some View {
        VStack(spacing: 0) {
            Button("Reset") { path = [] }.frame(height: 40)
            NavigationStack(path: $path) {
                Group {
                    switch kind {
                    case "link plain": ScrollView { LazyVStack { link.buttonStyle(.plain) } }
                    case "link": ScrollView { LazyVStack { link } }
                    case "row": List { link }
                    case "button", "toggle", "text": ScrollView { LazyVStack { Button { print("card") } label: { label }.buttonStyle(.plain) } }
                    default: VStack { ForEach(kinds, id: \.self) { name in Button("Show \(name)") { kind = name } } }
                    }
                }
                .navigationTitle("Cards")
                .navigationBarTitleDisplayMode(.inline)
                .navigationDestination(for: Int.self) { number in Text("Page \(number)").onAppear { print("page appears") } }
            }
        }
        .overlay {
            ZStack {
                spot("Spot card", card.minX + 30)
                spot("Spot middle", card.midX)
                spot("Spot inner", card.maxX - 33)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
        .onChange(of: isOn) { print("switch \(isOn)") }
    }

    private var link: some View { NavigationLink(value: 1) { label } }

    private var label: some View {
        HStack {
            Text("Card")
            Spacer()
            switch kind {
            case "toggle": Toggle("On", isOn: $isOn)
            case "text": Text("Tap").onTapGesture { print("tapped") }
            default: Button { print("saved") } label: { Image(systemName: "bookmark").frame(width: 34, height: 34) }.buttonStyle(.plain).accessibilityLabel("Save")
            }
        }
        .padding()
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { if path.isEmpty { card = $0 } }
    }

    private func spot(_ name: String, _ x: CGFloat) -> some View {
        Color.clear.frame(width: 4, height: 4).accessibilityElement().accessibilityLabel(name).position(x: x, y: card.midY)
    }
}
