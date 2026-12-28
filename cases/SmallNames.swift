import SwiftUI

/// Frames for names that have no recording yet: geometry effects, a group box, scene padding and a popover that stays one on an iPhone.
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

struct Shift: GeometryEffect {
    func effectValue(size: CGSize) -> ProjectionTransform { ProjectionTransform(CGAffineTransform(translationX: size.width / 2, y: 5)) }
}
struct Double2: GeometryEffect {
    func effectValue(size: CGSize) -> ProjectionTransform { ProjectionTransform(CGAffineTransform(scaleX: 2, y: 2)) }
}

struct SmallNames: View {
    @State private var page = 0
    @State private var isOpen = false
    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1 }.frame(height: 40)
            switch page {
            case 0:
                VStack(spacing: 60) {
                    Color.red.frame(width: 80, height: 20).background(Frame("plain"))
                    Color.red.frame(width: 80, height: 20).background(Frame("shifted")).modifier(Shift())
                    Color.red.frame(width: 80, height: 20).background(Frame("ignored")).modifier(Shift().ignoredByLayout())
                    Color.red.frame(width: 80, height: 20).background(Frame("doubled")).modifier(Double2())
                    Color.red.frame(width: 80, height: 20).background(Frame("transformed")).transformEffect(CGAffineTransform(translationX: 40, y: 5))
                    Color.red.frame(width: 80, height: 20).background(Frame("scaled")).scaleEffect(2)
                }
            case 1:
                VStack(spacing: 20) {
                    GroupBox { Text("alone").background(Frame("alone")) }.background(Frame("box alone"))
                    GroupBox("Title") { Text("titled").background(Frame("titled")) }.background(Frame("box titled"))
                    GroupBox { Color.gray.frame(height: 20).background(Frame("wide")) } label: { Text("Label").background(Frame("label")) }.background(Frame("box wide"))
                    Color.gray.frame(height: 20).background(Frame("scene")).scenePadding()
                }
            default:
                Button("Open") { isOpen = true }
                    .popover(isPresented: $isOpen) {
                        VStack { Text("inside").background(Frame("inside")); Button("Close") { isOpen = false } }
                            .padding().background(Frame("popover")).presentationCompactAdaptation(.popover)
                    }
            }
        }
    }
}
