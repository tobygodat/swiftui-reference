import SwiftUI
import UIKit

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

/// AsyncImage with a file that exists, one that does not, and no URL at all.
struct ImageLoads: View {
    private static let good: URL = {
        let url = URL.temporaryDirectory.appending(path: "picture.png")
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let data = UIGraphicsImageRenderer(size: CGSize(width: 60, height: 30), format: format).pngData { UIColor.red.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 60, height: 30)) }
        try! data.write(to: url)
        return url
    }()
    private let bad = URL.temporaryDirectory.appending(path: "missing.png")

    var body: some View {
        VStack(spacing: 12) {
            AsyncImage(url: Self.good).background(Box("a plain"))
            AsyncImage(url: Self.good, scale: 2).background(Box("b scale 2"))
            AsyncImage(url: Self.good) { $0.resizable() } placeholder: { Text("waiting") }.frame(width: 100, height: 40).background(Box("c resizable"))
            AsyncImage(url: Self.good) { $0.resizable().scaledToFit() } placeholder: { Text("waiting") }.frame(width: 100, height: 100).background(Box("d fit"))
            AsyncImage(url: bad).frame(width: 50, height: 20).background(Box("e missing"))
            AsyncImage(url: bad) { $0 } placeholder: { Text("still waiting") }.background(Box("f missing placeholder"))
            AsyncImage(url: nil) { $0 } placeholder: { Text("no address") }.background(Box("g nil"))
            AsyncImage(url: Self.good) { phase in named(phase) }.background(Box("h phase"))
            AsyncImage(url: bad) { phase in named(phase) }.background(Box("i phase missing"))
            AsyncImage(url: nil) { phase in named(phase) }.background(Box("j phase nil"))
        }
    }

    @ViewBuilder private func named(_ phase: AsyncImagePhase) -> some View {
        switch phase {
        case .empty: Text("empty")
        case .success(let image): HStack { Text("success"); image }
        case .failure: Text("failure, image \(phase.image == nil ? "nil" : "set")")
        @unknown default: Text("unknown")
        }
    }
}
