import SwiftUI

nonisolated(unsafe) private var seen: Set<String> = []

/// Prints a line only the first time, because Apple repeats some calls a different number of times.
private func once(_ line: String) { if seen.insert(line).inserted { print(line) } }

private func short(_ size: CGSize) -> String { "\(Int(size.width.rounded())),\(Int(size.height.rounded()))" }

struct Plate: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Text(name).frame(width: 300, height: 60).background(Color.yellow) }
}

/// Long and short presses on gestures that compete. Needs real touches.
struct PressForms: View {
    @GestureState private var pull = CGSize.zero
    @GestureState private var holds = false
    @State private var page = 0

    var body: some View {
        VStack(spacing: 14) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Plate("tap").onTapGesture { print("tap") }
                Plate("tap then long").onTapGesture { print("tap") }.onLongPressGesture { print("long") }
                Plate("long then tap").onLongPressGesture { print("long") }.onTapGesture { print("tap") }
                VStack { Plate("child").onTapGesture { print("child") } }
                    .gesture(DragGesture(minimumDistance: 0)
                        .onChanged { _ in once("parent starts") }
                        .onEnded { print("parent ends \(short($0.translation))"); seen = [] })
                Button("high") { print("high button") }.frame(height: 50).highPriorityGesture(TapGesture().onEnded { print("high gesture") })
                Button("same") { print("same button") }.frame(height: 50).simultaneousGesture(TapGesture().onEnded { print("same gesture") })
                Plate("one inside two").onTapGesture { print("one") }.onTapGesture(count: 2) { print("two") }
                Plate("off inside").disabled(true).onTapGesture { print("off inside") }
            default:
                Plate("sequence").gesture(LongPressGesture(minimumDuration: 0.2).sequenced(before: DragGesture()).onEnded { value in
                    if case .second(let pressed, let drag) = value { print("sequence \(pressed) \(drag.map { short($0.translation) } ?? "no drag")") }
                })
                Plate("hold").gesture(LongPressGesture(minimumDuration: 0.3)
                    .updating($holds) { value, state, _ in print("hold updating \(value)"); state = value }
                    .onChanged { print("hold changed \($0)") }
                    .onEnded { print("hold ended \($0), state \(holds)") })
                Plate("long parts").onLongPressGesture(minimumDuration: 0.5) { print("long") } onPressingChanged: { print("pressing \($0)") }
                Plate("drag").gesture(DragGesture()
                    .updating($pull) { value, state, _ in once("drag updating"); state = value.translation }
                    .onChanged { _ in once("drag changed, state \(pull == .zero ? "zero" : "moved")") }
                    .onEnded { print("drag ended \(short($0.translation)), state \(short(pull))"); seen = [] })
                    .onChange(of: pull == .zero) { print("state is \(pull == .zero ? "zero" : "moved")") }
            }
        }
    }
}
