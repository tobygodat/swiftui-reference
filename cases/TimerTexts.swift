import SwiftUI
import UIKit

/// `Text(timerInterval:)` and relative texts of other lengths, read 0.5 s after they appear and again 3 s later.
struct TimerTexts: View {
    @State private var base: Date?
    private func names(_ start: Date) -> [(String, Text)] {
        let from = start.addingTimeInterval(-10), to = start.addingTimeInterval(4_000)
        return [
            ("down", Text(timerInterval: from...to)),
            ("up", Text(timerInterval: from...to, countsDown: false)),
            ("down without hours", Text(timerInterval: from...to, showsHours: false)),
            ("up without hours", Text(timerInterval: start.addingTimeInterval(-7_500)...to, countsDown: false, showsHours: false)),
            ("paused down", Text(timerInterval: from...to, pauseTime: start.addingTimeInterval(-4))),
            ("paused up", Text(timerInterval: from...to, pauseTime: start.addingTimeInterval(-4), countsDown: false)),
            ("over down", Text(timerInterval: start.addingTimeInterval(-60)...start.addingTimeInterval(-20))),
            ("over up", Text(timerInterval: start.addingTimeInterval(-60)...start.addingTimeInterval(-20), countsDown: false)),
            ("not begun down", Text(timerInterval: start.addingTimeInterval(20)...start.addingTimeInterval(60))),
            ("not begun up", Text(timerInterval: start.addingTimeInterval(20)...start.addingTimeInterval(60), countsDown: false)),
            ("ends down", Text(timerInterval: from...start.addingTimeInterval(2))),
            ("relative week", Text(start.addingTimeInterval(-10 * 86_400), style: .relative)),
            ("relative two years", Text(start.addingTimeInterval(-800 * 86_400), style: .relative)),
            ("relative two days", Text(start.addingTimeInterval(-2 * 86_400 - 60), style: .relative)),
            ("relative minutes", Text(start.addingTimeInterval(-125), style: .relative)),
            ("relative soon", Text(start.addingTimeInterval(2), style: .relative)),
            ("offset soon", Text(start.addingTimeInterval(2), style: .offset)),
            ("offset week", Text(start.addingTimeInterval(-10 * 86_400), style: .offset)),
            ("timer soon", Text(start.addingTimeInterval(2), style: .timer)),
        ]
    }

    var body: some View {
        VStack(alignment: .leading) {
            Button("Read") { Task { await read() } }
            if let base {
                let all = names(base)
                ForEach(all.indices, id: \.self) { all[$0].1.accessibilityIdentifier("sample \($0)") }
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
            let shown = found.dropFirst()
            let all = names(start)
            if shown.count != all.count { print("\(shown.count) texts instead of \(all.count)") }
            for ((id, _), element) in zip(all, shown) {
                print("\(id): \(element.accessibilityLabel ?? "none") | \(String(format: "%.1f", element.accessibilityFrame.width))")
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
