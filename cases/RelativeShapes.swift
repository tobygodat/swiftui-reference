import SwiftUI

/// How round `ContainerRelativeShape` is at each corner, for containers of several shapes and different distances from their edges.
struct RelativeShapes: View {
    @State private var kind = "none"
    private let kinds = [
        ["none", "own", "ten", "fifty"], ["leading", "grid", "capsule", "circle"], ["clip", "back", "inset"],
    ]
    private let round = RoundedRectangle(cornerRadius: 40)

    var body: some View {
        VStack(spacing: 0) {
            ForEach(kinds, id: \.self) { row in
                HStack { ForEach(row, id: \.self) { name in Button("Show \(name)") { kind = name } } }.frame(height: 30)
            }
            Color.white.overlay { sample }
                .frame(width: 200, height: kind == "capsule" ? 100 : 200)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Box")
        }
    }

    private var red: some View { ContainerRelativeShape().fill(Color.red) }

    @ViewBuilder private var sample: some View {
        switch kind {
        case "own": red.containerShape(round)
        case "ten": red.padding(10).containerShape(round)
        case "fifty": red.padding(50).containerShape(round)
        case "leading": red.padding(.leading, 30).containerShape(round)
        case "grid":
            Grid(horizontalSpacing: 12, verticalSpacing: 12) {
                GridRow { red; red }
                GridRow { red; red }
            }
            .containerShape(RoundedRectangle(cornerRadius: 24))
        case "capsule": red.padding(10).containerShape(Capsule())
        case "circle": red.padding(10).containerShape(Circle())
        case "clip": Color.red.clipShape(ContainerRelativeShape()).padding(10).containerShape(round)
        case "back": Color.clear.background(.red, in: ContainerRelativeShape()).padding(10).containerShape(round)
        case "inset": ContainerRelativeShape().inset(by: 10).fill(Color.red).containerShape(round)
        default: red
        }
    }
}
