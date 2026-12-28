import SwiftUI

/// Which styles in front of a view fill the safe area that the view touches. `Next` stays in the middle of the screen.
struct OverlayEdges: View {
    @State private var page = 0
    private let fade = LinearGradient(colors: [.red, .blue], startPoint: .top, endPoint: .bottom)

    private var screen: some View {
        Button("Next") { page += 1 }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    var body: some View {
        switch page {
        case 0: screen.overlay(fade.opacity(0.5))
        case 1: screen.overlay(Color.green.opacity(0.5))
        case 2: screen.overlay(fade.opacity(0.5), ignoresSafeAreaEdges: [])
        case 3: screen.overlay(Color.green.opacity(0.5), ignoresSafeAreaEdges: .top)
        case 4: ZStack { Color.green.ignoresSafeArea().overlay(.thickMaterial); screen }
        case 5: ZStack { Color.green.overlay(.thickMaterial); screen }
        case 6: screen.overlay { fade.opacity(0.5) }
        case 7: screen.overlay(fade.opacity(0.5), in: Rectangle())
        default: screen.padding(.top, 10).overlay(fade.opacity(0.5)).padding(.top, 10)
        }
    }
}
