import SwiftUI

func short(_ point: CGPoint) -> String { "\(Int(point.x.rounded())),\(Int(point.y.rounded()))" }
func short(_ size: CGSize) -> String { "\(Int(size.width.rounded())),\(Int(size.height.rounded()))" }

struct Pad: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Text(name).frame(width: 300, height: 50).background(Color.yellow) }
}

/// Who hears a touch. Needs real touches.
struct GestureForms: View {
    @GestureState private var pull = CGSize.zero
    @GestureState private var holds = false
    @State private var moved = CGSize.zero
    @State private var page = 0
    @State private var dragging = false

    var body: some View {
        VStack(spacing: 10) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Text("pull \(short(pull)) moved \(short(moved)) holds \(holds ? "yes" : "no")")
                Pad("tap").onTapGesture { print("tap") }
                Pad("twice").onTapGesture(count: 2) { print("two taps") }
                Pad("both").onTapGesture(count: 2) { print("both: two") }.onTapGesture { print("both: one") }
                Pad("located").onTapGesture { point in print("tap at \(short(point))") }
                Pad("long").onLongPressGesture { print("long press") }
                Pad("long parts").onLongPressGesture(minimumDuration: 0.2, maximumDistance: 5) { print("long 0.2") } onPressingChanged: { print("pressing \($0)") }
                Pad("drag").gesture(DragGesture()
                    .updating($pull) { value, state, _ in state = value.translation }
                    .onChanged { if !dragging { dragging = true; print("drag starts at \(short($0.startLocation))") } }
                    .onEnded { dragging = false; print("drag ends \(short($0.translation)) at \(short($0.location))"); moved = $0.translation })
                Pad("drag at once").gesture(DragGesture(minimumDistance: 0, coordinateSpace: .global)
                    .onChanged { if !dragging { dragging = true; print("at once \(short($0.translation))") } }.onEnded { dragging = false; print("at once ends \(short($0.translation))") })
                Pad("hold").gesture(LongPressGesture(minimumDuration: 0.3).updating($holds) { value, state, _ in state = value }.onEnded { print("hold \($0)") })
            default:
                VStack { Pad("child").onTapGesture { print("child") } }.onTapGesture { print("parent") }
                VStack { Pad("high child").onTapGesture { print("high child") } }.highPriorityGesture(TapGesture().onEnded { print("high parent") })
                VStack { Pad("same child").onTapGesture { print("same child") } }.simultaneousGesture(TapGesture().onEnded { print("same parent") })
                VStack { Button("button child") { print("button child") } }.onTapGesture { print("button parent") }
                Pad("off").onTapGesture { print("off") }.disabled(true)
                Pad("no hits").onTapGesture { print("no hits") }.allowsHitTesting(false)
                HStack { Text("a gap"); Spacer(); Text("side") }.frame(width: 300).onTapGesture { print("only text") }
                HStack { Text("a shape"); Spacer(); Text("edge") }.frame(width: 300).contentShape(Rectangle()).onTapGesture { print("whole row") }
                Pad("sequence").gesture(LongPressGesture(minimumDuration: 0.2).sequenced(before: DragGesture()).onEnded { value in
                    if case .second(let pressed, let drag) = value { print("sequence \(pressed) \(short(drag?.translation ?? .zero))") }
                })
            }
        }
    }
}
