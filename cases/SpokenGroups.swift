import SwiftUI

/// What accessibility sees of grouped, hidden and renamed views.
struct SpokenGroups: View {
    @State private var log = "none"
    var body: some View {
        VStack(spacing: 14) {
            Text("Log \(log)")
            HStack { Text("one"); Text("two") }.accessibilityElement(children: .combine)
            HStack { Text("three"); Text("four") }.accessibilityElement(children: .ignore).accessibilityLabel("ignored pair")
            HStack { Text("five"); Text("six") }.accessibilityElement(children: .contain).accessibilityLabel("contained pair")
            HStack { Text("seven"); Button("press") { log = "pressed" } }.accessibilityElement(children: .combine)
            HStack { Text("eight"); Text("nine") }.accessibilityLabel("label only")
            Text("hidden").accessibilityHidden(true)
            Text("valued").accessibilityValue("40 percent")
            Text("heading").accessibilityAddTraits(.isHeader)
            Text("buttonlike").accessibilityAddTraits(.isButton)
            Button("not a button") {}.accessibilityRemoveTraits(.isButton)
            Text("acting").accessibilityAction(named: "Star") { log = "starred" }.accessibilityAction { log = "default" }
            Text("hinted").accessibilityHint("does nothing")
            Text("adjusts").accessibilityAdjustableAction { log = $0 == .increment ? "up" : "down" }
            Image(systemName: "star").accessibilityLabel("rating")
            Image(decorative: "none")
            Text("first").accessibilitySortPriority(-1)
        }
    }
}
