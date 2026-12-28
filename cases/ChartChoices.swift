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

/// What a selection holds during and after a touch.
struct ChartChoices: View {
    @State private var name: String?
    @State private var number: Double?
    @State private var angle: Double?
    var body: some View {
        VStack(spacing: 20) {
            Text("Name \(name ?? "none")")
            Chart(points([40, 90, 60])) { BarMark(x: .value("Name", names[$0.id]), y: .value("Count", $0.y)) }
                .chartXSelection(value: $name).frame(width: 340, height: 150).accessibilityElement().accessibilityLabel("Bars")
            Chart(points([40, 90, 60])) { LineMark(x: .value("X", $0.x), y: .value("Y", $0.y)) }
                .chartXSelection(value: $number).frame(width: 340, height: 150).accessibilityElement().accessibilityLabel("Line")
            Chart(points([50, 30, 20])) { SectorMark(angle: .value("Share", $0.y)).foregroundStyle(by: .value("Name", names[$0.id])) }
                .chartAngleSelection(value: $angle).frame(width: 340, height: 180).accessibilityElement().accessibilityLabel("Pie")
        }
        .onChange(of: name) { print("name \(name ?? "none")") }
        .onChange(of: number) { print("number \(number.map { n($0) } ?? "none")") }
        .onChange(of: angle) { print("angle \(angle.map { n($0) } ?? "none")") }
    }
}
