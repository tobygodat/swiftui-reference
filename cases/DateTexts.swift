import SwiftUI
import UIKit

struct Sample: Identifiable {
    let id: String
    let seconds: Double
    let style: Text.DateStyle
}

struct Ticks: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { Text("reading \($0.date.timeIntervalSince1970)") }
    }
}

/// `Text(_:style:)` with fixed dates, and with dates near now, read half a second after they appear and again 3 seconds later.
struct DateTexts: View {
    @State private var base: Date?
    private let fixed = Date(timeIntervalSince1970: 1_700_000_000)  // 2023-11-14 22:13:20 UTC
    private let samples: [Sample] =
        [-45, -8_583, 8_583, -100_000, -40_000_000].flatMap { seconds in
            [Sample(id: "relative \(Int(seconds))", seconds: seconds, style: .relative),
             Sample(id: "offset \(Int(seconds))", seconds: seconds, style: .offset)]
        } + [-45, 8_583, -100_000].map { Sample(id: "timer \(Int($0))", seconds: $0, style: .timer) }

    var body: some View {
        VStack(alignment: .leading) {
            Text(verbatim: "zone \(TimeZone.current.identifier) locale \(Locale.current.identifier)")
            Text(fixed, style: .date)
            Text(fixed, style: .time)
            Text("Seen \(fixed, style: .date) at \(fixed, style: .time)")
            VStack(alignment: .leading) {
                Text(fixed, style: .date)
                Text(fixed.addingTimeInterval(20_000), style: .date)
                Text(fixed, style: .time)
            }.environment(\.timeZone, TimeZone(identifier: "Asia/Tokyo")!)
            Button("Read") { Task { await read() } }
            if let base {
                Ticks()
                ForEach(samples) { sample in
                    Text(base.addingTimeInterval(sample.seconds), style: sample.style)
                }
            }
        }
        .environment(\.locale, Locale(identifier: "en_US"))
    }

    @MainActor func read() async {
        let start = Date()
        base = start
        for (name, wait) in [("after 0.5 s", 0.5), ("after 3.5 s", 3.5)] {
            try? await Task.sleep(for: .seconds(start.addingTimeInterval(wait).timeIntervalSinceNow))
            if abs(Date().timeIntervalSince(start) - wait) > 0.3 { print("late") }
            print("# \(name)")
            var found: [NSObject] = []
            UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first.map { find($0, &found) }
            let ticks = found.firstIndex { $0.accessibilityLabel?.hasPrefix("reading") == true } ?? found.count
            let shown = found.dropFirst(ticks + 1)
            if shown.count != samples.count { print("\(shown.count) texts instead of \(samples.count)") }
            for (sample, element) in zip(samples, shown) {
                let label = element.accessibilityLabel ?? "none"
                let plain = (label as NSString).size(withAttributes: [.font: UIFont.preferredFont(forTextStyle: .body)]).width
                print("\(sample.id): \(label) | \(String(format: "%.1f, as plain text %.1f", element.accessibilityFrame.width, plain))")
            }
        }
        base = nil
    }

    /// All elements of accessibility, top to bottom.
    @MainActor func find(_ view: UIView, _ found: inout [NSObject]) {
        var seen = Set<ObjectIdentifier>(), kept: [NSObject] = []
        func visit(_ object: NSObject) {
            guard seen.insert(ObjectIdentifier(object)).inserted else { return }
            kept.append(object)
            if object.isAccessibilityElement { return found.append(object) }
            for case let child as NSObject in object.accessibilityElements ?? [] { visit(child) }
            (object as? UIView)?.subviews.forEach(visit)
        }
        visit(view)
        found.sort { $0.accessibilityFrame.minY < $1.accessibilityFrame.minY }
    }
}
