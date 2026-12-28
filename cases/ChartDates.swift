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

/// Which dates an axis marks, in hours after the first one.
struct ChartDates: View {
    @State private var page = 0
    private let hours: [Double] = [1, 6, 24, 72, 168, 336, 720, 2160, 8760, 43800]
    private func said(_ v: AxisValue) -> String { v.as(Date.self).map { n($0.timeIntervalSince(start) / 3600) } ?? "none" }
    private func range(_ proxy: ChartProxy) -> [(String, String)] {
        [("range", proxy.xDomain(dataType: Date.self).map { n($0.timeIntervalSince(start) / 3600) }.joined(separator: " "))]
            + (0..<3).map { ("day \($0)", proxy.position(forX: day($0)).map { n($0) } ?? "none") }
    }
    private func week(_ count: Int) -> some View {
        Chart(points((0..<count).map { Double($0 % 5 + 1) })) { BarMark(x: .value("Day", day($0.id), unit: .day), y: .value("Y", $0.y)) }
    }
    var body: some View {
        VStack {
            Button("Next") { Notes.say(page); page = (page + 1) % 16 }
            Group {
                if page < hours.count {
                    Chart(points([1, 4, 2, 3])) { LineMark(x: .value("When", hour($0.x / 3 * hours[page])), y: .value("Y", $0.y)) }
                        .chartXAxis { AxisMarks { v in AxisGridLine(); AxisValueLabel { Told(key: "x \(two(v.index))", text: said(v)) } } }
                } else if page < 13 {
                    week([7, 14, 30][page - 10]).chartXAxis { AxisMarks { v in AxisGridLine(); AxisValueLabel { Told(key: "x \(two(v.index))", text: said(v)) } } }
                } else if page == 13 {
                    week(14).chartXAxis { AxisMarks(values: .automatic(desiredCount: 5)) { v in AxisGridLine(); AxisValueLabel { Told(key: "x \(two(v.index))", text: said(v)) } } }
                } else if page == 14 {
                    week(14).chartXAxis { AxisMarks(values: .stride(by: .day, count: 3)) { v in AxisGridLine(); AxisValueLabel { Told(key: "x \(two(v.index))", text: said(v)) } } }
                } else {
                    Chart(points([1, 4, 2, 3])) { LineMark(x: .value("When", hour(5 + $0.x * 10)), y: .value("Y", $0.y)) }
                        .chartXAxis { AxisMarks(values: .automatic(roundLowerBound: false, roundUpperBound: false)) { v in AxisGridLine(); AxisValueLabel { Told(key: "x \(two(v.index))", text: said(v)) } } }
                }
            }
            .told(range).frame(width: 340, height: 200).id(page)
        }
    }
}
