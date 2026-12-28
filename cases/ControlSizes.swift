import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct ControlSizes: View {
    @State private var page = 0
    @State private var on = true
    @State private var log = "none"
    private let sizes: [(String, ControlSize)] = [("mini", .mini), ("small", .small), ("regular", .regular), ("large", .large), ("extraLarge", .extraLarge)]
    var body: some View {
        VStack(spacing: 8) {
            Button("Next") { page += 1 }
            Text("Log \(log)")
            switch page {
            case 0:
                ForEach(sizes, id: \.0) { name, size in
                    HStack {
                        Button("Go") {}.buttonStyle(.bordered).background(Box("bordered \(name)"))
                        Button("Go") {}.buttonStyle(.borderedProminent).background(Box("prominent \(name)"))
                        Button("Go", systemImage: "star") {}.labelStyle(.iconOnly).buttonStyle(.bordered).background(Box("icon \(name)"))
                        ProgressView().background(Box("spinner \(name)"))
                    }.controlSize(size)
                }
            case 1:
                ForEach(sizes, id: \.0) { name, size in
                    Button("Go") {}.buttonStyle(.bordered).buttonBorderShape(.circle).controlSize(size).background(Box("circle \(name)"))
                }
                Button("Shape") {}.buttonStyle(.bordered).buttonBorderShape(.capsule).background(Box("capsule"))
                Button("Shape") {}.buttonStyle(.bordered).buttonBorderShape(.roundedRectangle).background(Box("rounded"))
                Button("Shape") {}.buttonStyle(.bordered).buttonBorderShape(.roundedRectangle(radius: 2)).background(Box("radius"))
                Toggle("Small", isOn: $on).controlSize(.small).background(Box("toggle small"))
                Toggle("Mini", isOn: $on).controlSize(.mini).background(Box("toggle mini"))
            default:
                Button(action: { log = "action" }, label: { Text("Old order") }).background(Box("a action label"))
                Button("Remove", role: .destructive, action: { log = "remove" }).background(Box("b destructive"))
                Button(role: .cancel, action: { log = "cancel" }) { Text("Stop") }.background(Box("c cancel"))
                Button(role: .close) { log = "close" }.background(Box("d close"))
                Button(role: .confirm) { log = "confirm" }.background(Box("e confirm"))
                Button("Bin", systemImage: "trash", role: .destructive) { log = "bin" }.background(Box("f image role"))
                Button("Borderless") {}.buttonStyle(BorderlessButtonStyle()).background(Box("g borderless"))
                Button("Plain") {}.buttonStyle(PlainButtonStyle()).background(Box("h plain"))
                Button("Hidden", role: .destructive) {}.labelsHidden().background(Box("i hidden"))
            }
        }
    }
}
