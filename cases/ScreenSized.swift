import SwiftUI

/// Where a rectangle as large as the whole screen and a text beside it land in a stack, with and without `ignoresSafeArea`.
struct ScreenSized: View {
    @State private var kind = ""

    var body: some View {
        switch kind {
        case "ignoring":
            ZStack {
                Rectangle().fill(.blue).frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height).told("rectangle").ignoresSafeArea()
                Text("Hi").told("text")
            }.told("stack")
        case "keeping":
            ZStack {
                Rectangle().fill(.blue).frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height).told("rectangle")
                Text("Hi").told("text")
            }.told("stack")
        default:
            VStack { ForEach(["ignoring", "keeping"], id: \.self) { name in Button("Show \(name)") { kind = name } } }
        }
    }
}

extension View {
    func told(_ name: String) -> some View {
        onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { box in
            print("~\(name): " + [box.minX, box.minY, box.width, box.height].map { String(format: "%.2f", $0) }.joined(separator: " "))
        }
    }
}
