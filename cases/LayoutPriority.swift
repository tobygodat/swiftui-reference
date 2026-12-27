import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct LayoutPriority: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 0) {
                Box("a priority 1").layoutPriority(1)
                Box("a priority 0")
            }.frame(width: 200, height: 20)
            HStack(spacing: 0) {
                Box("b priority 1").layoutPriority(1)
                Box("b min 50").frame(minWidth: 50)
            }.frame(width: 200, height: 20)
            HStack(spacing: 0) {
                Box("c max 80, priority 1").frame(maxWidth: 80).layoutPriority(1)
                Box("c priority 0")
                Box("c priority 0, second")
            }.frame(width: 200, height: 20)
            HStack(spacing: 0) {
                Box("d priority 2, max 60").frame(maxWidth: 60).layoutPriority(2)
                Box("d priority 1").layoutPriority(1)
                Box("d min 30").frame(minWidth: 30)
            }.frame(width: 200, height: 20)
            HStack(spacing: 0) {
                Box("e priority -1").layoutPriority(-1)
                Box("e priority 0")
            }.frame(width: 200, height: 20)
        }
    }
}
