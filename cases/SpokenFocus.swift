import SwiftUI

/// What `@AccessibilityFocusState` holds when no assistive technology is running.
struct SpokenFocus: View {
    enum Place { case title, button }
    @AccessibilityFocusState private var isOn: Bool
    @AccessibilityFocusState private var place: Place?
    @AccessibilityFocusState(for: .voiceOver) private var spoken: Bool

    var body: some View {
        VStack(spacing: 20) {
            Text("Title \(isOn ? "on" : "off")").accessibilityFocused($isOn)
            Text("Named").accessibilityFocused($place, equals: .title)
            Button("Set flag") {
                isOn = true
                print("at once \(isOn)")
            }
            .accessibilityFocused($place, equals: .button)
            Button("Set place") {
                place = .title
                print("at once \(String(describing: place))")
            }
            Button("Set spoken") {
                spoken = true
                print("at once \(spoken)")
            }
            .accessibilityFocused($spoken)
            Button("Read") { print("later \(isOn) \(String(describing: place)) \(spoken)") }
        }
        .onChange(of: isOn) { print("flag \(isOn)") }
        .onChange(of: place) { print("place \(String(describing: place))") }
        .onAppear { print("start \(isOn) \(String(describing: place)) \(spoken)"); isOn = true; print("set on appear \(isOn)") }
    }
}
