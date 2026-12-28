import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

/// Which columns grow for a cell that takes several of them, and in what order such cells are looked at.
struct GridSpans: View {
    @State private var page = 0
    var body: some View {
        VStack(spacing: 20) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    GridRow { Box("a two").frame(width: 100, height: 10).gridCellColumns(2); Box("a 3").frame(width: 10, height: 10) }
                    Box("a wide").frame(width: 200, height: 10)
                    GridRow { Box("a 4").frame(width: 10, height: 10); Box("a 5").frame(width: 10, height: 10); Box("a 6").frame(width: 10, height: 10) }
                }
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    Box("b wide").frame(width: 200, height: 10)
                    GridRow { Box("b two").frame(width: 100, height: 10).gridCellColumns(2); Box("b 3").frame(width: 10, height: 10) }
                    GridRow { Box("b 4").frame(width: 10, height: 10); Box("b 5").frame(width: 10, height: 10); Box("b 6").frame(width: 10, height: 10) }
                }
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    GridRow { Box("c two").frame(height: 10).gridCellColumns(2); Box("c 3").frame(width: 10, height: 10) }
                    Box("c wide").frame(height: 10)
                    GridRow { Box("c 4").frame(width: 10, height: 10); Box("c 5").frame(width: 10, height: 10); Box("c 6").frame(width: 10, height: 10) }
                }.frame(width: 300)
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    GridRow { Box("d two").frame(height: 10).gridCellColumns(2); Box("d 3").frame(width: 10, height: 10) }
                    GridRow { Box("d 4").frame(width: 10, height: 10); Box("d 5").frame(width: 30, height: 10); Box("d 6").frame(width: 10, height: 10) }
                }.frame(width: 300)
            default:
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    GridRow { Color.clear.gridCellUnsizedAxes(.horizontal).frame(height: 10); Box("e 2").frame(width: 10, height: 10) }
                    Box("e wide").frame(height: 10)
                    GridRow { Box("e 3").frame(width: 10, height: 10); Box("e 4").frame(width: 10, height: 10) }
                }.frame(width: 300)
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    GridRow { Box("f 1").frame(height: 10); Box("f 2").frame(width: 10, height: 10) }
                    Box("f wide").frame(width: 200, height: 10)
                }.fixedSize()
                Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 0, verticalSpacing: 0) {
                    GridRow { Box("g open").gridCellUnsizedAxes(.vertical); Text("Text"); Box("g box").frame(width: 10, height: 30) }
                }.frame(width: 300, height: 100)
            }
        }
    }
}
