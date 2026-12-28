import Combine
import SwiftUI

/// What older spellings of actions, focus and scene storage do and print.
struct ActionNames: View {
    enum Spot: Hashable { case first, second }
    @SceneStorage("count") private var count = 0
    @FocusState private var spot: Spot?
    @State private var texts = ["", ""]
    @State private var number = 0
    @State private var stopped = true
    private let sent = PassthroughSubject<Int, Never>()

    var body: some View {
        VStack(spacing: 12) {
            Text("Count \(count) number \(number)")
            Button("Count") { count += 1 }
            Button("Send") { sent.send(number + 1) }
            Button("First") { spot = .first }
            Button("Second") { spot = .second }
            Button("None") { spot = nil }
            TextField("One", text: $texts[0]).focused($spot, equals: .first)
            TextField("Two", text: $texts[1]).focused($spot, equals: .second)
            Text("Tapped").onTapGesture(perform: tapped)
            Text("Twice").onTapGesture(count: 2, perform: tapped)
            Text("Both").gesture(SimultaneousGesture(TapGesture().onEnded { print("both: tap") }, LongPressGesture(minimumDuration: 0.4).onEnded { print("both: press \($0)") }))
            Text("Local").frame(width: 200, height: 40).background(Color.gray)
                .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .local).onChanged { _ in }.onEnded { print("local starts \(Int($0.startLocation.x.rounded())) \(Int($0.startLocation.y.rounded()))") })
            Button("Clock") { stopped.toggle() }
            TimelineView(.animation(minimumInterval: 1, paused: stopped)) { context in
                let _ = context.date
                Text(stopped ? "stopped" : "running")
            }
        }
        .onReceive(sent, perform: { number = $0; print("received \($0)") })
        .onChange(of: count) { print("count \($0) to \($1)") }
        .onChange(of: spot) { print("focus \(name($0)) to \(name($1))") }
    }

    private func tapped() { print("tapped") }
    private func name(_ spot: Spot?) -> String { spot.map { "\($0)" } ?? "none" }
}
