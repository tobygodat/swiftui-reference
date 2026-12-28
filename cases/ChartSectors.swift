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

/// Rings and pies, with a legend and without one.
struct ChartSectors: View {
    @State private var page = 0
    @State private var angle: Double?
    private let shares = points([50, 30, 20])
    @ViewBuilder private var shown: some View {
        switch page {
        case 0: Chart(shares) { SectorMark(angle: .value("Share", $0.y)).foregroundStyle(by: .value("Name", names[$0.id])) }
        case 1:
            Chart(shares) { SectorMark(angle: .value("Share", $0.y), innerRadius: .ratio(0.5), angularInset: 1).foregroundStyle(by: .value("Name", names[$0.id])).cornerRadius(4) }
                .chartLegend(position: .trailing).chartForegroundStyleScale(range: [Color.red, .green, .blue])
        case 2:
            Chart(shares) { SectorMark(angle: .value("Share", $0.y), innerRadius: .ratio(0.5), outerRadius: $0.id == 1 ? 90 : 70, angularInset: 4).foregroundStyle([Color.red, .green, .blue][$0.id]).cornerRadius(12) }
                .chartBackground { _ in Text("Middle") }
        default:
            Chart(shares) { SectorMark(angle: .value("Share", $0.y), innerRadius: .fixed(40), outerRadius: .inset(10)).foregroundStyle([Color.red, .green, .blue][$0.id]) }
        }
    }
    var body: some View {
        VStack {
            Button("Next") { Notes.say(page); page = (page + 1) % 4 }
            shown.told().frame(width: 340, height: 220).id(page)
        }
    }
}
