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

/// An element without looks at a place in the plot, so that a check can read the color there.
struct Spot: View {
    let name: String, at: CGPoint?
    var body: some View {
        if let at { Color.clear.frame(width: 4, height: 4).accessibilityElement().accessibilityLabel(name).position(at) }
    }
}

/// The colors that a chart gives to names and to bars without a style, on light and dark ground.
struct ChartColors: View {
    @State private var isDark = false
    var body: some View {
        VStack {
            Button("Dark") { isDark.toggle() }
            Chart(points([4, 4, 4, 4, 4, 4, 4, 4])) { BarMark(x: .value("Name", names[$0.id]), y: .value("Count", $0.y)).foregroundStyle(by: .value("Name", names[$0.id])) }
                .chartOverlay { proxy in
                    GeometryReader { g in
                        let plot = g[proxy.plotFrame!]
                        ForEach(names, id: \.self) { name in
                            Spot(name: "\(name) bar", at: proxy.position(for: (name, 2.0)).map { CGPoint(x: plot.minX + $0.x, y: plot.minY + $0.y) })
                        }
                        // Between two bars, on a line of the axis and off it.
                        Spot(name: "off line", at: proxy.position(for: ("Ada", 2.5)).map { CGPoint(x: plot.minX + 1, y: plot.minY + $0.y) })
                    }
                }
                .frame(width: 340, height: 220)
            Chart(points([4])) { BarMark(x: .value("Name", names[$0.id]), y: .value("Count", $0.y)) }
                .chartOverlay { proxy in
                    GeometryReader { g in
                        let plot = g[proxy.plotFrame!]
                        Spot(name: "plain bar", at: CGPoint(x: plot.midX, y: plot.midY))
                    }
                }
                .frame(width: 340, height: 160)
        }
        .preferredColorScheme(isDark ? .dark : .light)
    }
}
