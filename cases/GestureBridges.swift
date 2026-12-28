import SwiftUI
import UIKit

private struct Pan: UIGestureRecognizerRepresentable {
    let name: String
    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer { print(name, "make"); return UIPanGestureRecognizer() }
    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        guard recognizer.state == .began || recognizer.state == .ended else { return }
        func text(_ p: CGPoint) -> String { "\(Int(p.x.rounded())) \(Int(p.y.rounded()))" }
        let place = context.converter
        print(name, recognizer.state == .began ? "began" : "ended", "in view", text(recognizer.location(in: recognizer.view)))
        if recognizer.state == .ended {
            print(name, "local", text(place.localLocation), "global", text(place.location(in: .global)), "named", text(place.location(in: .named("room"))))
            print(name, "moved", text(place.localTranslation ?? CGPoint(x: -1, y: -1)))
        }
    }
}

private struct Tap: UIGestureRecognizerRepresentable {
    let action: (CGPoint) -> Void
    func makeUIGestureRecognizer(context: Context) -> UITapGestureRecognizer { UITapGestureRecognizer() }
    func handleUIGestureRecognizerAction(_ recognizer: UITapGestureRecognizer, context: Context) { action(context.converter.localLocation) }
}

/// The points a bridged gesture recognizer reports in each coordinate space, also in a scaled view. Needs real touches.
struct GestureBridges: View {
    var body: some View {
        VStack(spacing: 40) {
            Text("Plain").frame(width: 200, height: 120).background(.yellow).gesture(Pan(name: "plain"))
            Text("Scaled").frame(width: 100, height: 60).background(.orange).gesture(Pan(name: "scaled")).scaleEffect(2).frame(width: 200, height: 120)
            Text("Tapped").frame(width: 200, height: 80).background(.green).gesture(Tap { print("tapped", Int($0.x.rounded()), Int($0.y.rounded())) })
        }
        .padding(30)
        .coordinateSpace(.named("room"))
    }
}
