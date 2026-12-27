import Combine
import SwiftUI

final class Feed: ObservableObject {
    @Published var count = 0
    let current = CurrentValueSubject<Int, Never>(10)
    let events = PassthroughSubject<String, Never>()
}

struct Child: View {
    let feed: Feed

    var body: some View {
        let _ = print("body child")
        Text("Child")
            .onReceive(feed.current) { print("child received \($0)") }
            .onAppear { print("child appeared") }
            .onDisappear { print("child disappeared") }
    }
}

struct ReceiveOrder: View {
    @StateObject private var feed = Feed()
    @State private var shown = true
    @State private var last = "none"
    @State private var total = 0

    var body: some View {
        let _ = print("body parent")
        VStack {
            Text("Last \(last), total \(total)")
                .onAppear { print("text appeared, before onReceive") }
                .onReceive(feed.$count) { print("text received \($0), property is \(feed.count)"); total += $0 }
                .onAppear { print("text appeared, after onReceive") }
            Button("Count") { print("count"); feed.count += 1; print("count ends") }
            Button("Event") { print("event"); feed.events.send("a"); feed.events.send("b"); print("event ends") }
            Button("Current") { print("current"); feed.current.send(11); print("current ends") }
            Button("Show or hide") { shown.toggle() }
            if shown { Child(feed: feed) }
        }
        .onReceive(feed.events) { print("parent received \($0)"); last = $0 }
        .onReceive(Just(7)) { print("fixed Just \($0)") }
        .onReceive(Just(total)) { print("Just total \($0)") }
        .onAppear { print("parent appeared") }
    }
}
