import SwiftUI

/// Whether a background without a shape takes on the corners of the `containerShape` around it.
struct BareBackgrounds: View {
    @State private var kind = "none"
    private let round = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        VStack(spacing: 0) {
            HStack { ForEach(["grid", "stack", "scroll"], id: \.self) { name in Button("Show \(name)") { kind = name } } }.frame(height: 30)
            Color.green.overlay { sample }
                .frame(width: 300, height: 640)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Box")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.green)
    }

    private var bare: some View { Color.clear.frame(height: 80).padding(10).background() }

    private var grid: some View {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            bare
            Color.clear.frame(height: 80).padding(10).background(.red)
            Color.clear.frame(height: 80).padding(10).background(Color.red)
            Color.clear.frame(height: 80).padding(10).background { Color.red }
            Color.clear.frame(height: 80).padding(10).clipShape(ContainerRelativeShape()).background()
            Color.red.frame(height: 80)
        }
        .containerShape(round)
    }

    @ViewBuilder private var sample: some View {
        switch kind {
        case "grid": grid
        case "stack":
            VStack(spacing: 12) { bare; Spacer(minLength: 0) }.containerShape(round)
        case "scroll":
            ScrollView { grid }.background(Color(uiColor: .systemGroupedBackground)).background()
        default: EmptyView()
        }
    }
}
