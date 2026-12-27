import SwiftUI

struct Width: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

struct Inside: View {
    let width: CGFloat
    @State private var taps = 0
    init(_ width: CGFloat) { self.width = width }
    var body: some View {
        let _ = print("inside body \(Int(width))")
        VStack {
            Text("Inside \(Int(width)), \(taps) taps")
            Button("Tap inside") { taps += 1 }
        }
        .onAppear { print("inside appears \(Int(width))") }
        .onDisappear { print("inside disappears") }
    }
}

/// When a GeometryReader's closure runs, and what it already knows then.
struct GeometryOrder: View {
    @State private var narrow = false
    @State private var count = 0
    @State private var measured: CGFloat = 0
    @State private var seen: CGSize = .zero
    @State private var shows = true

    var body: some View {
        let _ = print("root body")
        VStack {
            Text("Measured \(Int(measured))")
            Text("Seen \(Int(seen.width)) by \(Int(seen.height))")
            Button("Narrow") { narrow.toggle() }
            Button("Count \(count)") { count += 1 }
            Button("Both") { count += 1; narrow.toggle() }
            Button("Hide") { shows.toggle() }
            if shows {
                GeometryReader { proxy in
                    let _ = print("closure \(Int(proxy.size.width)) by \(Int(proxy.size.height)), count \(count)")
                    Inside(proxy.size.width)
                        .preference(key: Width.self, value: proxy.size.width)
                        .onAppear { print("content appears \(Int(proxy.size.width))") }
                        .onChange(of: proxy.size) { old, new in print("size changes \(Int(old.width)) to \(Int(new.width))") }
                }
                .frame(width: narrow ? 200 : 300, height: 100)
                .onAppear { print("reader appears") }
            }
            Color.gray.frame(width: narrow ? 120 : 160, height: 30)
                .onGeometryChange(for: CGSize.self) { $0.size } action: { print("geometry \(Int($0.width))"); seen = $0 }
        }
        .onPreferenceChange(Width.self) { value in
            print("preference \(Int(value))")
            Task { @MainActor in measured = value }
        }
        .onAppear { print("root appears") }
    }
}
