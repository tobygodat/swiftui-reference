import Charts
import SwiftUI

/// Where a chart puts the names on its y axis, and how much room titles and ticks take. The bars are clear, so only
/// the axis has ink. `cell R C` is a part of the first name's band, 34 x 15 points.
struct ChartNames: View {
    @State private var page = 0

    private func names(_ position: AxisMarkPosition?) -> some View {
        Chart(["Wide", "Name"], id: \.self) { BarMark(x: .value("Count", 5), y: .value("Name", $0)).foregroundStyle(.clear) }
            .chartXAxis(.hidden)
            .chartYAxis { if let position { AxisMarks(position: position) } else { AxisMarks() } }
    }
    private var plain: some View { Chart(["Ada", "Bob"], id: \.self) { BarMark(x: .value("Name", $0), y: .value("Count", 50)) } }

    @ViewBuilder private var shown: some View {
        switch page {
        case 0: names(nil)
        case 1: names(.leading)
        case 2: plain.chartXAxisLabel { Color.clear.frame(width: 20, height: 10) }
        case 3: plain.chartYAxisLabel { Color.clear.frame(width: 20, height: 10) }
        case 4: plain.chartXAxisLabel("People", spacing: 0)
        case 5: plain.chartXAxis { AxisMarks { _ in AxisTick(); AxisValueLabel() } }
        default: plain.chartXAxis { AxisMarks { _ in AxisValueLabel() } }
        }
    }

    var body: some View {
        VStack {
            Button("Next") { page = (page + 1) % 7 }
            Text("Page \(page)")
            shown.chartOverlay { proxy in
                GeometryReader { g in
                    let plot = g[proxy.plotFrame!]
                    let _ = print("page \(page) plot \(Int((plot.minX * 100).rounded())) \(Int((plot.minY * 100).rounded())) \(Int((plot.width * 100).rounded())) \(Int((plot.height * 100).rounded()))")
                    if page < 2 {
                        ForEach(0..<40, id: \.self) { i in
                            Color.clear.frame(width: 34, height: 15).accessibilityElement().accessibilityLabel("cell \(i / 10) \(i % 10)")
                                .position(x: Double(i % 10) * 34 + 17, y: Double(i / 10) * 15 + 7.5)
                        }
                    }
                }
            }
            .frame(width: 340, height: page < 2 ? 120 : 200).id(page)
        }
    }
}
