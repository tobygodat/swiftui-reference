import SwiftUI

struct Frame: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View {
        Color.clear.onGeometryChange(for: String.self) { proxy in
            let box = proxy.frame(in: .global)
            return [box.minX, box.minY, box.width, box.height].map { String(format: "%.2f", $0) }.joined(separator: " ")
        } action: { print("~\(name): \($0)") }
    }
}

/// Where an iPhone puts a popover that stays one, and what a tap outside it reaches.
struct PopoverPlaces: View {
    @State private var kind = ""
    @State private var isOpen = false

    private func opener(_ name: String = "Open") -> some View { Button(name) { isOpen = true }.background(Frame("button")) }

    var body: some View {
        switch kind {
        case "top":
            VStack { opener().popover(isPresented: $isOpen) { small }; Spacer() }
        case "left":
            HStack { opener().popover(isPresented: $isOpen) { Color.yellow.frame(width: 200, height: 60).background(Frame("content")).presentationCompactAdaptation(.popover) }; Spacer() }
        case "long":
            opener().popover(isPresented: $isOpen) {
                Text("This is a long text that is much wider than the screen of any phone, so it has to break somewhere").background(Frame("content")).presentationCompactAdaptation(.popover)
            }
        case "tall":
            opener().popover(isPresented: $isOpen) { Color.yellow.frame(width: 100, height: 700).background(Frame("content")).presentationCompactAdaptation(.popover) }
        case "sheet":
            opener().sheet(isPresented: $isOpen) {
                VStack { Text("content"); Button("Close") { isOpen = false } }.frame(maxWidth: .infinity, maxHeight: .infinity).background(Frame("content")).presentationCompactAdaptation(.fullScreenCover)
            }
        case "outside":
            VStack(spacing: 100) {
                opener().popover(isPresented: $isOpen) { small.onDisappear { print("content disappears") } }
                Button { print("below tapped") } label: { Color.green.frame(height: 300) }.accessibilityLabel("Below")
            }
            .onChange(of: isOpen) { print("open \(isOpen)") }
        default:
            VStack { ForEach(["top", "left", "long", "tall", "sheet", "outside"], id: \.self) { name in Button(name) { kind = name } } }
        }
    }

    private var small: some View { Text("content").padding().background(Frame("content")).presentationCompactAdaptation(.popover) }
}
