import SwiftUI

/// A property that keeps a state and counts its own updates.
struct Counted: DynamicProperty {
    let given: Int
    @State private var kept = 0
    var stored = 0
    init(given: Int) { self.given = given; print("property init \(given)") }
    var value: Int { get { kept } nonmutating set { kept = newValue } }
    mutating func update() {
        stored += 1
        print("update: given \(given), kept \(kept), stored \(stored)")
    }
}

struct Child: View {
    let given: Int
    private var counted: Counted
    init(given: Int) { self.given = given; counted = Counted(given: given) }
    var body: some View {
        let _ = print("child body: given \(given), kept \(counted.value), stored \(counted.stored)")
        Button("Change state") { counted.value += 1; print("changed") }
            .onAppear { print("child appears") }
    }
}

/// When `update()` of a dynamic property runs, next to the bodies around it.
struct UpdateOrder: View {
    @State private var given = 1
    @State private var other = 0
    var body: some View {
        let _ = print("parent body")
        VStack {
            Child(given: given)
            Button("Pass another") { given += 1 }
            Button("Pass the same") { other += 1 }
            Text("Other \(other)")
        }
    }
}
