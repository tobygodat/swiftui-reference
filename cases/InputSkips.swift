import SwiftUI

// Which children run again when their parent does, by the kind of value they were given.

final class Box { var count = 0 }

struct Item: Equatable {
    let id: Int
    var name: String
    static func == (a: Item, b: Item) -> Bool { a.id == b.id }
}
struct Plain { var name: String; var list: [Int] }

struct TakesText: View { let text: String; var body: some View { let _ = print("TakesText.body"); Text(text) } }
struct TakesPlain: View { let plain: Plain; var body: some View { let _ = print("TakesPlain.body"); Text(plain.name) } }
struct TakesItem: View { let item: Item; var body: some View { let _ = print("TakesItem.body"); Text("Item \(item.id)") } }
struct TakesBox: View { let box: Box; var body: some View { let _ = print("TakesBox.body"); Text("Box \(box.count)") } }
struct TakesNothing: View { var body: some View { let _ = print("TakesNothing.body"); Text("Global \(total)") } }
struct TakesBinding: View {
    @Binding var value: Int
    var body: some View { let _ = print("TakesBinding.body"); Button("Unread binding") { value += 1 } }
}
struct TakesAction: View {
    let name: String
    let action: () -> Void
    var body: some View { let _ = print("TakesAction.\(name).body"); Button(name, action: action) }
}
struct TakesContent<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View { let _ = print("TakesContent.body"); content }
}
struct HasInitialState: View {
    @State private var start: Int
    init(_ start: Int) { _start = State(initialValue: start) }
    var body: some View { let _ = print("HasInitialState.body"); Text("Started \(start)") }
}
struct Same: View, Equatable {
    let id: Int
    let name: String
    nonisolated static func == (a: Same, b: Same) -> Bool { a.id == b.id }
    var body: some View { let _ = print("Same.body"); Text("Same \(id)") }
}

@MainActor var total = 0

struct InputSkips: View {
    @State private var redraws = 0
    @State private var number = 0
    @State private var box = Box()
    let action: () -> Void = { total += 0 }

    var body: some View {
        let _ = print("InputSkips.body")
        VStack {
            TakesText(text: "The same long text, longer than fifteen bytes, \(redraws / 100)")
            TakesPlain(plain: Plain(name: "Plain \(redraws / 100)", list: [redraws / 100]))
            TakesItem(item: Item(id: 1, name: "\(redraws)"))
            TakesBox(box: box)
            TakesNothing()
            TakesBinding(value: $number)
            HasInitialState(redraws)
            Same(id: 1, name: "\(redraws)")
        }
        VStack {
            TakesAction(name: "Captures nothing") { total += 1 }
            TakesAction(name: "Captures self") { redraws += 1 }
            TakesAction(name: "Passed on", action: action)
            TakesAction(name: "Captures box") { [box] in box.count += 1 }
            TakesContent { Text("Fixed content") }
            TakesContent { Button("Number") { number += 1 } }
            Text("Redraws \(redraws), number \(number)")
        }
    }
}
