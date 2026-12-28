import SwiftUI

/// What two fingers report on one square, to a pinch gesture, a turn gesture and both together. Needs real touches.
struct PinchTurns: View {
    @State private var page = 0
    @State private var speeds = false

    func number(_ value: Double) -> String { String(format: "%.3f", value) }
    func say(_ word: String, _ value: MagnifyGesture.Value) {
        print(word, "size", number(value.magnification), "from", number(value.startAnchor.x), number(value.startAnchor.y), "at", number(value.startLocation.x), number(value.startLocation.y))
        if speeds { print(word, "speed", number(value.velocity)) }
    }
    func say(_ word: String, _ value: RotateGesture.Value) {
        print(word, "turn", number(value.rotation.degrees), "from", number(value.startAnchor.x), number(value.startAnchor.y), "at", number(value.startLocation.x), number(value.startLocation.y))
        if speeds { print(word, "speed", number(value.velocity.degrees)) }
    }
    func say(_ word: String, _ value: SimultaneousGesture<MagnifyGesture, RotateGesture>.Value) {
        print(word, "both", value.first == nil ? "no size" : "size", value.second == nil ? "no turn" : "turn")
        if let size = value.first { say(word, size) }
        if let turn = value.second { say(word, turn) }
    }
    var square: some View {
        Color.yellow.frame(width: 200, height: 200).contentShape(Rectangle()).accessibilityElement().accessibilityLabel("Square")
    }

    var body: some View {
        VStack(spacing: 20) {
            Button("Next") { page += 1; print("page \(page)") }
            Button("Speeds") { speeds = true }
            switch page {
            case 0: square.gesture(MagnifyGesture().onChanged { say("changed", $0) }.onEnded { say("ended", $0) })
            case 1: square.gesture(RotateGesture().onChanged { say("changed", $0) }.onEnded { say("ended", $0) })
            default: square.gesture(MagnifyGesture().simultaneously(with: RotateGesture()).onChanged { say("changed", $0) }.onEnded { say("ended", $0) })
            }
        }
    }
}
