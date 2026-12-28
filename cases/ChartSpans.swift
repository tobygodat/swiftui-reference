import Charts
import SwiftUI

/// Which dates and numbers an automatic axis marks for ranges of many lengths. Next prints the page and goes on.
@MainActor enum Marks {
    static var seen: [Int: String] = [:]
    static func say(_ page: String) {
        print("\(page): \(seen.sorted { $0.key < $1.key }.map(\.value).joined(separator: " "))")
        seen = [:]
    }
}
func short(_ value: Double) -> String { let r = (value * 1000).rounded() / 1000; return r == r.rounded() ? String(Int(r)) : String(r) }

struct Mark: View {
    let index: Int, text: String
    var body: some View {
        let _ = Marks.seen[index] = text
        Text("a")
    }
}

struct ChartSpans: View {
    @State private var page = 0
    private let start = Calendar.current.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: 7, minute: 20))!
    /// In hours after the start.
    private let hours: [Double] = [0.05, 0.25, 0.5, 2, 3, 4, 8, 10, 12, 16, 36, 48, 96, 120, 240, 480, 960, 1440, 1800, 2880, 3600, 4380, 6570, 13140, 17520, 26280, 70080, 175200]
    private let numbers: [Double] = [1, 4, 6, 9, 10, 16, 21, 45, 65, 1.3, 1100]

    var body: some View {
        VStack {
            Button("Next") {
                Marks.say(page < hours.count ? "hours \(short(hours[page]))" : "number \(short(numbers[(page - hours.count) % numbers.count]))")
                page = (page + 1) % (hours.count + numbers.count)
            }
            Group {
                if page < hours.count {
                    Chart([0.0, 1], id: \.self) { LineMark(x: .value("When", start.addingTimeInterval($0 * hours[page] * 3600)), y: .value("Y", $0)) }
                        .chartXAxis { AxisMarks { v in AxisValueLabel { Mark(index: v.index, text: short((v.as(Date.self) ?? start).timeIntervalSince(start) / 3600)) } } }
                } else {
                    Chart([0.0, 1], id: \.self) { LineMark(x: .value("X", $0), y: .value("Y", $0 * numbers[page - hours.count])) }
                        .chartYAxis { AxisMarks { v in AxisValueLabel { Mark(index: v.index, text: short(v.as(Double.self) ?? .nan)) } } }
                }
            }
            .frame(width: 340, height: 200).id(page)
        }
    }
}
