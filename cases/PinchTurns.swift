import SwiftUI

/// When a pinch gesture, a turn gesture and both together start and end, and with which values. Needs real touches.
/// Only the first change is printed, because the ones in between differ from run to run. So does the start of an app's first gesture, so nothing prints before "Print".
struct PinchTurns: View {
    final class Seen { var last = "" }

    @State private var page = 0
    @State private var prints = false
    @State private var seen = Seen()

    func number(_ value: Double) -> String { String(format: "%.3f", value) }
    func text(_ value: MagnifyGesture.Value?) -> String {
        guard let value else { return "no size" }
        return "size \(number(value.magnification)) from \(number(value.startAnchor.x)) \(number(value.startAnchor.y)) at \(number(value.startLocation.x)) \(number(value.startLocation.y))"
    }
    func text(_ value: RotateGesture.Value?) -> String {
        guard let value else { return "no turn" }
        return "turn \(number(value.rotation.degrees)) from \(number(value.startAnchor.x)) \(number(value.startAnchor.y)) at \(number(value.startLocation.x)) \(number(value.startLocation.y))"
    }
    func changed(_ kind: String, _ text: String) {
        guard prints, seen.last != kind else { return }
        seen.last = kind
        print("changed", text)
    }
    func ended(_ text: String) {
        seen.last = ""
        if prints { print("ended", text) }
    }
    var square: some View {
        Color.yellow.frame(width: 200, height: 200).contentShape(Rectangle()).accessibilityElement().accessibilityLabel("Square")
    }

    var body: some View {
        VStack(spacing: 20) {
            Button("Next") { page += 1; seen.last = ""; print("page \(page)") }
            Button("Print") { prints = true; seen.last = ""; print("prints") }
            switch page {
            case 0:
                square.gesture(MagnifyGesture().onChanged { changed("size", text($0)) }.onEnded { ended(text($0)) })
            case 1:
                square.gesture(RotateGesture().onChanged { changed("turn", text($0)) }.onEnded { ended(text($0)) })
            case 2:
                square.gesture(MagnifyGesture().simultaneously(with: RotateGesture())
                    .onChanged { changed("\($0.first != nil) \($0.second != nil)", text($0.first) + ", " + text($0.second)) }
                    .onEnded { ended(text($0.first) + ", " + text($0.second)) })
            default:
                square.gesture(
                    MagnifyGesture().onChanged { value in if prints, !seen.last.contains("size") { seen.last += "size"; print("changed", text(value)) } }
                        .onEnded { value in seen.last = seen.last.replacingOccurrences(of: "size", with: ""); print("ended", text(value)) }
                        .simultaneously(with: RotateGesture()
                            .onChanged { value in if prints, !seen.last.contains("turn") { seen.last += "turn"; print("changed", text(value)) } }
                            .onEnded { value in seen.last = seen.last.replacingOccurrences(of: "turn", with: ""); print("ended", text(value)) }))
            }
        }
    }
}
