import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct GridCells: View {
    @State private var page = 0
    var body: some View {
        VStack(spacing: 20) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Grid {
                    GridRow { Box("a 1").frame(width: 40, height: 20); Box("a 2").frame(width: 20, height: 30) }
                    GridRow { Box("a 3").frame(width: 20, height: 20); Box("a 4").frame(width: 60, height: 20) }
                }
                Grid(alignment: .topLeading, horizontalSpacing: 4, verticalSpacing: 6) {
                    GridRow { Box("b 1").frame(width: 40, height: 20); Box("b 2").frame(width: 20, height: 30); Box("b 3").frame(width: 10, height: 10) }
                    Box("b wide").frame(height: 10)
                    GridRow { Box("b 4").frame(width: 60, height: 20) }
                    GridRow(alignment: .bottom) { Box("b 5").frame(width: 20, height: 20); Box("b 6").frame(width: 20, height: 40) }
                }
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    GridRow { Box("c 1").frame(height: 20); Box("c 2").frame(width: 50, height: 20) }
                    GridRow { Box("c 3").frame(width: 30, height: 20); Box("c 4").frame(height: 20) }
                }.frame(width: 200)
            case 1:
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    GridRow { Box("d wide").frame(height: 20).gridCellColumns(2); Box("d 3").frame(width: 30, height: 20) }
                    GridRow { Box("d 4").frame(width: 30, height: 20); Box("d 5").frame(width: 60, height: 20); Box("d 6").frame(width: 10, height: 20) }
                }
                Grid {
                    GridRow { Text("Name"); Text("A longer value") }
                    Divider()
                    GridRow { Text("Longer name").gridColumnAlignment(.trailing); Text("Value") }
                }
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    GridRow { Box("e 1").frame(width: 60, height: 60); Box("e 2").frame(width: 20, height: 20).gridCellAnchor(.bottomTrailing) }
                    GridRow { Color.clear.gridCellUnsizedAxes([.horizontal, .vertical]); Box("e 4").frame(width: 70, height: 20) }
                }
            default:
                ViewThatFits { Box("f wide").frame(width: 500, height: 20); Box("f narrow").frame(width: 100, height: 20) }
                ViewThatFits(in: .horizontal) { Box("g tall").frame(width: 80, height: 90); Box("g unused").frame(width: 50, height: 20) }.frame(height: 40)
                ViewThatFits { Box("h wide").frame(width: 500, height: 20); Box("h last").frame(width: 450, height: 20) }
                ViewThatFits { Text("A long sentence that needs much more room than the frame has"); Text("Short") }.frame(width: 100)
            }
        }
    }
}
