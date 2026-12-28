import Charts
import SwiftUI

struct Point: Identifiable {
    let id: Int, x: Double, y: Double, kind: String
}

let points = [(0, 0.0, 2.0, "Red"), (1, 1.0, 7.0, "Red"), (2, 2.0, 4.0, "Red"), (3, 0.0, 5.0, "Blue"), (4, 1.0, 1.0, "Blue"), (5, 2.0, 9.0, "Blue")]
    .map { Point(id: $0.0, x: $0.1, y: $0.2, kind: $0.3) }
let days = (0..<6).map { Date(timeIntervalSince1970: 1_790_000_000 + Double($0) * 86_400) }

/// A named view inside the chart shows where the scale puts a value.
struct Spot: View {
    let name: String
    var body: some View { Color.clear.frame(width: 1, height: 1).accessibilityElement().accessibilityLabel(name) }
}

struct ChartScreens: View {
    @State private var page = 0

    var body: some View {
        VStack {
            Button("Next") { page += 1 }
            Text("Page \(page)")
            chart.frame(width: 300, height: 200).accessibilityIdentifier("chart")
        }
        .environment(\.timeZone, TimeZone(identifier: "UTC")!)
        .environment(\.locale, Locale(identifier: "en_US"))
    }

    @ViewBuilder var chart: some View {
        switch page {
        case 0:
            Chart(points) { point in
                LineMark(x: .value("X", point.x), y: .value("Y", point.y)).foregroundStyle(by: .value("Kind", point.kind))
            }
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    let area = geometry[proxy.plotFrame!]
                    ForEach(points) { p in
                        Spot(name: "at \(p.id)").position(x: area.minX + (proxy.position(forX: p.x) ?? -1), y: area.minY + (proxy.position(forY: p.y) ?? -1))
                    }
                    Text("plot \(Int(area.minX * 10)) \(Int(area.minY * 10)) \(Int(area.width * 10)) \(Int(area.height * 10))")
                }
            }
        case 1:
            Chart(points) { point in
                BarMark(x: .value("X", point.kind), y: .value("Y", point.y)).annotation { Text("top \(point.id)") }
            }
        case 2:
            Chart(points) { point in
                BarMark(x: .value("Y", point.y), y: .value("Kind", point.kind))
            }
            .chartXAxis { AxisMarks(values: [0, 7, 14]) { value in AxisGridLine(); AxisValueLabel { Text("v\(value.as(Int.self) ?? -1)") } } }
            .chartYAxis { AxisMarks(position: .leading) }
        case 3:
            Chart(days, id: \.self) { day in
                AreaMark(x: .value("Day", day, unit: .day), y: .value("Y", 10 + day.timeIntervalSince1970.truncatingRemainder(dividingBy: 7)))
            }
            .chartYScale(domain: 0...20)
            .chartXAxis { AxisMarks(values: .stride(by: .day)) { _ in AxisTick(); AxisValueLabel { Text("day") } } }
        case 4:
            Chart(points) { point in
                PointMark(x: .value("X", point.x), y: .value("Y", point.y))
                RuleMark(y: .value("Limit", 6)).annotation(position: .top, alignment: .leading) { Text("limit") }
            }
            .chartYAxis(.hidden)
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    let area = geometry[proxy.plotFrame!]
                    Text("plot \(Int(area.minX * 10)) \(Int(area.minY * 10)) \(Int(area.width * 10)) \(Int(area.height * 10))")
                }
            }
        default:
            Chart(points.prefix(3)) { point in
                SectorMark(angle: .value("Y", point.y), innerRadius: .ratio(0.5), angularInset: 2).foregroundStyle(by: .value("Kind", "\(point.id)"))
            }
        }
    }
}
