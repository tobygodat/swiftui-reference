import SwiftUI

/// Says which animation moves a number, and shows the number a part of the way.
struct Named: CustomAnimation {
    nonisolated(unsafe) static var part = 0.5
    let name: String

    func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        Self.part >= 1 ? nil : value.scaled(by: Self.part)
    }
    func shouldMerge<V: VectorArithmetic>(previous: Animation, value: V, time: TimeInterval, context: inout AnimationContext<V>) -> Bool {
        print("~ \(name) asked to merge")
        return false
    }
}
func named(_ name: String, delay: Double = 0) -> Animation { Animation(Named(name: name)) }

/// Shows the number that it has now, and prints the animation of each change.
struct Number: View, Animatable {
    let name: String
    var value: Double
    var animatableData: Double { get { value } set { value = newValue } }
    init(_ name: String, _ on: Bool) { self.name = name; value = on ? 100 : 0 }
    var body: some View { Text("\(name) \(Int(value.rounded()))") }
}

extension View {
    func tells(_ name: String) -> some View {
        transaction { print("~ \(name): \($0.animation.map { ($0.base as? Named)?.name ?? "other" } ?? "none")\($0.disablesAnimations ? ", disabled" : "")") }
    }
}

struct AnimationChoice: View {
    @State private var on = false
    @State private var other = false
    var body: some View {
        VStack(spacing: 2) {
            HStack {
                Button("With") { withAnimation(named("with")) { on.toggle() } }
                Button("Without") { on.toggle() }
                Button("Disabled") { var t = Transaction(animation: named("with")); t.disablesAnimations = true; withTransaction(t) { on.toggle() } }
                Button("Other") { withAnimation(named("with")) { other.toggle() } }
            }
            HStack {
                Button("End") { Named.part = 1 }
                Button("Hold") { Named.part = 0.5 }
                Button("Both") { withAnimation(named("first")) { on.toggle() }; withAnimation(named("second")) { other.toggle() } }
                Button("Inner") { withAnimation(named("outer")) { on.toggle(); withAnimation(named("inner")) { other.toggle() } } }
            }
            Toggle("Bound", isOn: $on.animation(named("binding")))
            Number("plain", on).tells("plain")
            Number("other", other)
            Number("value", on).animation(named("value"), value: on)
            Number("other value", on).animation(named("value"), value: other)
            Number("nil value", on).animation(nil, value: on)
            Number("always", on).animation(named("always"))
            Number("inner outer", on).tells("inner outer").animation(named("near"), value: on).animation(named("far"), value: on)
            Number("cleared", on).transaction { $0.animation = nil }
            Number("set", on).transaction { $0.animation = named("set") }
            Number("cleared for", on).transaction(value: on) { $0.animation = nil }
            HStack { Number("child", on); Number("child value", on).animation(named("own"), value: on) }.animation(named("row"), value: on)
        }
    }
}
