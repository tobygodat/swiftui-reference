import SwiftUI

/// Which backgrounds fill the safe area that their view touches. `Next` stays in the middle of the screen.
struct StyleEdges: View {
    @State private var page = 0
    private let fade = LinearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom)

    private var screen: some View {
        Button("Next") { page += 1 }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    var body: some View {
        switch page {
        case 0: screen.background(fade)
        case 1: screen.background(Color.green)
        case 2: screen.background(fade, ignoresSafeAreaEdges: [])
        case 3: screen.background(Color.green, ignoresSafeAreaEdges: .top)
        case 4: screen.background(Color.green.gradient)
        case 5: ZStack { Color.green.ignoresSafeArea(); screen.background(.thickMaterial) }
        case 6: screen.background { fade }
        case 7: screen.background(fade, in: Rectangle())
        case 8: screen.background(fade as LinearGradient, alignment: .center)
        case 9: screen.padding(.top, 1).background(fade)
        default: screen.padding(.top, 10).background(fade).padding(.top, 10)
        }
    }
}
