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

/// Which numbers an automatic axis marks, for bars and lines of different sizes, and the range of the scale.
struct ChartNumbers: View {
    @State private var page = 0
    private let bars: [([Double], Double)] = [
        ([1, 3, 2], 200), ([4, 7, 5], 200), ([12, 23, 18], 200), ([60, 97, 40], 200), ([90, 140, 120], 200), ([800, 1234, 500], 200),
        ([250_000, 90_000], 200), ([0.1, 0.42, 0.3], 200), ([-50, 80, 20], 200), ([60, 97, 40], 80), ([60, 97, 40], 120), ([60, 97, 40], 400),
    ]
    private let lines: [[Double]] = [[60, 97, 80], [1000, 1040, 1015], [-3, -8, -5], [5, 5, 5], [0.001, 0.004]]
    var body: some View {
        VStack {
            Button("Next") { Notes.say(page); page = (page + 1) % 17 }
            if page < bars.count {
                Chart(points(bars[page].0)) { BarMark(x: .value("Name", names[$0.id]), y: .value("Count", $0.y)) }
                    .numbersOnY().told { [("range", $0.yDomain(dataType: Double.self).map { n($0) }.joined(separator: " "))] }
                    .frame(width: 340, height: bars[page].1).id(page)
            } else {
                Chart(points(lines[page - bars.count])) { LineMark(x: .value("X", $0.x), y: .value("Y", $0.y)) }
                    .numbersOnY()
                    .chartXAxis { AxisMarks { v in AxisGridLine(); AxisValueLabel { Told(key: "x \(two(v.index))", text: n(v.as(Double.self) ?? .nan)) } } }
                    .told { [("range", $0.yDomain(dataType: Double.self).map { n($0) }.joined(separator: " ")), ("x range", $0.xDomain(dataType: Double.self).map { n($0) }.joined(separator: " "))] }
                    .frame(width: 340, height: 200).id(page)
            }
        }
    }
}
