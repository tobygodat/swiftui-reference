import SwiftUI
struct Marks: PreferenceKey {
    static let defaultValue: [String: Anchor<CGRect>] = [:]
    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) { value.merge(nextValue()) { $1 } }
}
struct Dots: PreferenceKey {
    static let defaultValue: [Anchor<CGPoint>] = []
    static func reduce(value: inout [Anchor<CGPoint>], nextValue: () -> [Anchor<CGPoint>]) { value += nextValue() }
}
struct Anchors: View {
    @State private var chosen = "One"
    @State private var gap = 10.0
    var body: some View {
        VStack(spacing: gap) {
            ForEach(["One", "Second", "The third"], id: \.self) { name in
                Button(name) { chosen = name }.padding(6)
                    .anchorPreference(key: Marks.self, value: .bounds) { [name: $0] }
            }
            HStack(spacing: 40) {
                Text("left").anchorPreference(key: Dots.self, value: .trailing) { [$0] }
                Text("right").anchorPreference(key: Dots.self, value: .leading) { [$0] }
                Text("both").anchorPreference(key: Dots.self, value: .bottom) { [$0] }
                    .transformAnchorPreference(key: Dots.self, value: .point(CGPoint(x: 3, y: 4))) { $0.append($1) }
            }
            Button("Spread") { gap = 30 }
        }
        .overlayPreferenceValue(Marks.self) { marks in
            GeometryReader { proxy in
                if let mark = marks[chosen] {
                    let box = proxy[mark]
                    Text("mark").frame(width: box.width, height: box.height, alignment: .bottomTrailing).offset(x: box.minX, y: box.minY)
                    Text("\(chosen) \(Int(box.minX.rounded())) \(Int(box.minY.rounded())) \(Int(box.width.rounded())) \(Int(box.height.rounded()))").offset(y: -60)
                }
            }
        }
        .backgroundPreferenceValue(Dots.self) { dots in
            GeometryReader { proxy in
                Text(dots.map { "\(Int(proxy[$0].x.rounded())),\(Int(proxy[$0].y.rounded()))" }.joined(separator: " ")).offset(y: -90)
            }
        }
    }
}
