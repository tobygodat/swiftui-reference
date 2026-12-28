import SwiftUI

/// The accessory above a tab bar.
struct BottomAccessory: View {
    @State private var page = 0
    @State private var isOn = true

    struct Shown: View {
        @Environment(\.tabViewBottomAccessoryPlacement) private var placement
        var body: some View {
            let _ = print("placement", placement.map { "\($0)" } ?? "nil")
            HStack { Text("Playing"); Spacer(); Button("Stop") { print("stop") } }.padding(.horizontal, 14)
        }
    }

    var tabs: some View {
        TabView {
            Tab("Home", systemImage: "house") {
                ScrollView { VStack { ForEach(0..<40, id: \.self) { Text("Row \($0)").frame(maxWidth: .infinity) } } }
                    .background(Color.yellow)
                    .overlay { VStack { Button("Next") { page += 1 }; Button("Turn") { isOn.toggle() } } }
            }
            Tab("Other", systemImage: "star") { Text("Second") }
        }
    }

    var body: some View {
        switch page {
        case 0: tabs.tabViewBottomAccessory { Shown() }
        case 1: tabs.tabViewBottomAccessory(isEnabled: isOn) { Shown() }
        default: tabs.tabViewBottomAccessory { Text("Small") }
        }
    }
}
