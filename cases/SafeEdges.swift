import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

/// Which edges a view crosses with the older `edgesIgnoringSafeArea` and with `ignoresSafeArea`.
struct SafeEdges: View {
    @State private var page = 0
    var body: some View {
        ZStack {
            switch page {
            case 0: Box("old all").edgesIgnoringSafeArea(.all)
            case 1: Box("old top").edgesIgnoringSafeArea(.top)
            case 2: Box("old bottom").edgesIgnoringSafeArea(.bottom)
            case 3: Box("old horizontal").edgesIgnoringSafeArea(.horizontal)
            case 4: Box("old vertical").edgesIgnoringSafeArea(.vertical)
            case 5: Box("new all").ignoresSafeArea(.all)
            case 6: Box("new edges all").ignoresSafeArea(edges: .all)
            case 7: Box("keyboard only").ignoresSafeArea(.keyboard)
            case 8: Box("fixed").frame(width: 100, height: 100).edgesIgnoringSafeArea(.top)
            case 9: VStack(spacing: 0) { Box("upper").edgesIgnoringSafeArea(.top); Box("middle"); Box("lower").edgesIgnoringSafeArea(.bottom) }
            case 10: VStack { Box("small").frame(height: 60); Spacer() }.edgesIgnoringSafeArea(.top)
            default: Box("behind text").overlay(alignment: .top) { Text("On top") }.edgesIgnoringSafeArea(.top)
            }
            Button("Next") { page += 1 }
        }
    }
}
