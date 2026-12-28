import SwiftUI

/// Rows without a height of their own: how tall a view that can grow gets beside a taller one.
struct RowFills: View {
    private func bar(_ name: String) -> some View {
        Color.blue.accessibilityElement().accessibilityLabel(name)
    }

    private func words(_ name: String) -> some View {
        Text("\(name) one\n\(name) two\n\(name) three")
    }

    var body: some View {
        VStack(spacing: 20) {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    HStack { bar("A bar").frame(width: 4); words("A") }
                    HStack { words("B"); VStack { Text("B short") }.frame(maxHeight: .infinity).background(bar("B behind")) }
                    HStack(alignment: .top) { bar("C bar").frame(width: 4); words("C"); bar("C wide") }
                }
            }
            .frame(height: 240)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 10) {
                    HStack { bar("D bar").frame(width: 4); words("D") }
                }
            }
            .frame(height: 80)
            HStack { bar("E bar").frame(width: 4); words("E") }.fixedSize()
            HStack { bar("F bar").frame(width: 4); words("F") }.fixedSize(horizontal: false, vertical: true)
            VStack { words("G"); bar("G line").frame(height: 4) }.fixedSize()
        }
    }
}
