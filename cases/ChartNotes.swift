import Charts
import SwiftUI

/// What the chart on screen says about itself. Next prints it, sorted, and goes on. The last word about a thing counts.
@MainActor enum Notes {
    static var seen: [String: String] = [:]
    static func note(_ key: String, _ value: String) { seen[key] = value }
    static func say(_ page: Int) {
        for (key, value) in seen.sorted(by: { $0.key < $1.key }) { print("\(page) \(key): \(value)") }
        seen = [:]
    }
}
func n(_ value: Double) -> String { let r = (value * 100).rounded() / 100; return r == r.rounded() && abs(r) < 1e15 ? String(Int(r)) : String(r) }
func n(_ f: CGRect) -> String { "\(n(f.minX)) \(n(f.minY)) \(n(f.width)) \(n(f.height))" }

/// A label of an axis with the frame that it gets in the chart.
struct Told: View {
    let key: String, text: String
    var body: some View {
        Text(text).background(GeometryReader { g in
            let _ = Notes.note(key, "\(text) at \(n(g.frame(in: .global)))")
            Color.clear
        })
    }
}
func two(_ i: Int) -> String { i < 10 ? "0\(i)" : "\(i)" }

extension View {
    /// Notes where the plot is, and what else `more` asks the chart.
    func told(_ more: @escaping (ChartProxy) -> [(String, String)] = { _ in [] }) -> some View {
        chartOverlay { proxy in
            GeometryReader { g in
                let _ = Notes.note("chart", n(g.frame(in: .global)))
                let _ = proxy.plotFrame.map { Notes.note("plot", n(g[$0])) }
                let _ = more(proxy).forEach { Notes.note($0.0, $0.1) }
                Color.clear.allowsHitTesting(false)
            }
        }
    }
    func numbersOnY() -> some View {
        chartYAxis { AxisMarks { v in AxisGridLine(); AxisValueLabel { Told(key: "y \(two(v.index))", text: n(v.as(Double.self) ?? .nan)) } } }
    }
}
let start = Calendar.current.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: 0))!
func day(_ i: Int) -> Date { Calendar.current.date(byAdding: .day, value: i, to: start)! }
func hour(_ d: Double) -> Date { start.addingTimeInterval(d * 3600) }
let names = ["Ada", "Bob", "Cleo", "Dan", "Eve", "Finn", "Gus", "Hal"]
struct Point: Identifiable { let id: Int; let x: Double, y: Double; var kind = "" }
func points(_ ys: [Double], kind: String = "", from: Int = 0) -> [Point] { ys.enumerated().map { Point(id: from + $0.offset, x: Double($0.offset), y: $0.element, kind: kind) } }

/// Where annotations go, also when there is no room, and how much the plot shrinks for them.
struct ChartNotes: View {
    @State private var page = 0
    private let low = points([40, 90, 60])
    private func bars(_ position: AnnotationPosition, _ alignment: Alignment = .center) -> some View {
        Chart(low) { p in
            BarMark(x: .value("Name", names[p.id]), y: .value("Count", p.y)).annotation(position: position, alignment: alignment, spacing: 4) { Told(key: "note \(p.id)", text: n(p.y)) }
        }
    }
    @ViewBuilder private var shown: some View {
        switch page {
        case 0: bars(.automatic)
        case 1: bars(.top)
        case 2: bars(.overlay)
        case 3: bars(.bottom, .leading)
        case 4:
            Chart {
                ForEach(low) { BarMark(x: .value("Name", names[$0.id]), y: .value("Count", $0.y)) }
                RuleMark(x: .value("Name", "Cleo")).annotation(position: .top, spacing: 8) { Told(key: "rule", text: "A long note here") }
            }
        default:
            Chart {
                ForEach(low) { BarMark(x: .value("Name", names[$0.id]), y: .value("Count", $0.y)) }
                RuleMark(y: .value("Goal", 80)).annotation(position: .trailing, spacing: 4) { Told(key: "goal", text: "Goal") }
                RuleMark(y: .value("Goal", 20)).annotation(position: .top, alignment: .trailing) { Told(key: "least", text: "Least") }
            }
        }
    }
    var body: some View {
        VStack {
            Button("Next") { Notes.say(page); page = (page + 1) % 6 }
            shown.told { [("range", $0.yDomain(dataType: Double.self).map { n($0) }.joined(separator: " "))] }.frame(width: 340, height: 220).id(page)
        }
    }
}
