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

/// Where the plot goes beside axes and legends of each kind. The labels are the chart's own.
struct ChartPlaces: View {
    @State private var page = 0
    private let sales = points([40, 90, 60], kind: "East") + points([70, 30, 50], kind: "West", from: 3)
    private var plain: some View {
        Chart(points([40, 90, 60])) { BarMark(x: .value("Name", names[$0.id]), y: .value("Count", $0.y)) }
    }
    private var kinds: some View {
        Chart(sales) { BarMark(x: .value("Name", names[Int($0.x)]), y: .value("Count", $0.y)).foregroundStyle(by: .value("Side", $0.kind)) }
    }
    @ViewBuilder private var shown: some View {
        switch page {
        case 0: plain
        case 1: plain.chartYAxis { AxisMarks(position: .leading) }
        case 2: plain.chartXAxis(.hidden)
        case 3: plain.chartYAxis(.hidden)
        case 4: plain.chartXAxis(.hidden).chartYAxis(.hidden)
        case 5: plain.chartXAxis { AxisMarks(position: .top) }
        case 6: plain.chartYAxis { AxisMarks { _ in AxisGridLine(); AxisTick(); AxisValueLabel() } }
        case 7: kinds
        case 8: kinds.chartLegend(position: .top)
        case 9: kinds.chartLegend(position: .trailing)
        case 10: kinds.chartLegend(.hidden)
        case 11: plain.chartXAxisLabel("People").chartYAxisLabel("Boxes")
        default: plain.chartPlotStyle { $0.frame(width: 200, height: 100) }
        }
    }
    var body: some View {
        VStack {
            Button("Next") { Notes.say(page); page = (page + 1) % 13 }
            shown.told { p in
                (0..<3).map { ("bar \($0)", p.position(forX: names[$0]).map { n($0) } ?? "none") } + [0.0, 50, 100].map { ("y \(n($0))", p.position(forY: $0).map { n($0) } ?? "none") }
            }
            .frame(width: 340, height: 200).id(page)
        }
    }
}
