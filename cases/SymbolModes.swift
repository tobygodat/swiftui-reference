import SwiftUI

struct SymbolModes: View {
    @State private var page = 0
    private let modes: [(String, SymbolRenderingMode)] = [("mono", .monochrome), ("layers", .hierarchical), ("palette", .palette), ("multi", .multicolor)]
    var body: some View {
        VStack(spacing: 16) {
            Button("Next") { page += 1 }
            ForEach(modes, id: \.0) { name, mode in
                Group {
                    switch page {
                    case 0: Image(systemName: "square.fill").symbolRenderingMode(mode)
                    case 1: Image(systemName: "square.fill").symbolRenderingMode(mode).foregroundStyle(.red)
                    case 2: Image(systemName: "square.fill").symbolRenderingMode(mode).foregroundStyle(.red, .blue)
                    default: Image(systemName: "externaldrive.fill.badge.plus").symbolRenderingMode(mode).foregroundStyle(.red, .blue)
                    }
                }
                .font(.system(size: 60)).accessibilityElement().accessibilityLabel(name)
            }
            Image(systemName: "square.fill").renderingMode(.original).foregroundStyle(.red).font(.system(size: 60)).accessibilityElement().accessibilityLabel("original")
            Image(systemName: "square.fill").renderingMode(.template).foregroundStyle(.red).font(.system(size: 60)).accessibilityElement().accessibilityLabel("template")
        }
    }
}
