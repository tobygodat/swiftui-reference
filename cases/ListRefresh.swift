import SwiftUI

struct RefreshButton: View {
    @Environment(\.refresh) private var refresh
    var body: some View {
        Button("Refresh by code") { Task { await refresh?(); print("code returned") } }
        Text(verbatim: "action \(refresh != nil)")
    }
}

/// Pulling a list down with a finger, and when the action starts and ends.
struct ListRefresh: View {
    @State private var count = 3
    @State private var waiting: CheckedContinuation<Void, Never>?

    var body: some View {
        VStack {
            Button("Finish") { print("finish \(waiting != nil)"); waiting?.resume(); waiting = nil }
            Text(verbatim: "waiting \(waiting != nil) rows \(count)")
            RefreshButton()
            List(0..<count, id: \.self) { Text("row \($0)") }
                .refreshable {
                    print("refresh starts")
                    await withCheckedContinuation { waiting = $0 }
                    count += 1
                    print("refresh ends, cancelled \(Task.isCancelled)")
                }
        }
        .refreshable { print("outer refresh") }
    }
}
