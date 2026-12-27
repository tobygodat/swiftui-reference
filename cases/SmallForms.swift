import SwiftUI

/// Hidden labels, disclosure groups, and the room that a spacer takes when nothing is left.
struct SmallForms: View {
    @State private var on = true
    @State private var size = 1
    @State private var open = false

    var body: some View {
        VStack(spacing: 12) {
            HStack { Text("Ab"); Spacer(); Text("Cd") }.fixedSize()
            HStack(spacing: 0) { Text("Ef"); Spacer(); Text("Gh") }.fixedSize()
            HStack { Text("10").font(.system(size: 30)).bold(); Spacer() }.frame(width: 44)
            HStack { Text("Wifi"); Toggle("Wireless", isOn: $on).labelsHidden(); Text("after") }
            HStack { Text("Pick"); Picker("Size", selection: $size) { Text("Small").tag(1); Text("Large").tag(2) }.labelsHidden(); Text("next") }
            LabeledContent("Plain", value: "7")
            DisclosureGroup("More", isExpanded: $open) { Text("Inside") }
            Text("End")
        }
    }
}
