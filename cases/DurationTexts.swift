import SwiftUI

private let styles: [(String, DateComponentsFormatter.UnitsStyle)] = [
    ("positional", .positional), ("abbreviated", .abbreviated), ("short", .short), ("full", .full), ("spellOut", .spellOut), ("brief", .brief),
]
private let zeros: [(String, DateComponentsFormatter.ZeroFormattingBehavior)] = [
    ("default", .default), ("pad", .pad), ("none", []), ("leading", .dropLeading), ("middle", .dropMiddle), ("trailing", .dropTrailing), ("all", .dropAll),
]
private let times: [Double] = [0, 5, 59.4, 59.6, 65, 600, 3600, 3605, 3660, 34890, 90061, 700000, 40_000_000, -65, -3665]

private func made(_ units: NSCalendar.Unit, _ style: DateComponentsFormatter.UnitsStyle, _ change: (DateComponentsFormatter) -> Void = { _ in }) -> DateComponentsFormatter {
    let formatter = DateComponentsFormatter()
    formatter.allowedUnits = units
    formatter.unitsStyle = style
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    calendar.timeZone = TimeZone(identifier: "UTC")!
    formatter.calendar = calendar
    change(formatter)
    return formatter
}
private func show(_ name: String, _ formatter: DateComponentsFormatter, _ values: [Double] = times) {
    print(name + ": " + values.map { formatter.string(from: $0) ?? "nil" }.joined(separator: " | "))
}

struct DurationTexts: View {
    var body: some View {
        Text("durations").onAppear {
            let plain = DateComponentsFormatter()
            print("defaults", plain.allowedUnits.rawValue, plain.unitsStyle.rawValue, plain.zeroFormattingBehavior.rawValue, plain.maximumUnitCount)
            for (name, style) in styles {
                show("hms \(name)", made([.hour, .minute, .second], style))
                show("ms \(name)", made([.minute, .second], style))
                show("dhm \(name)", made([.day, .hour, .minute], style))
                show("all units \(name)", made([.year, .month, .weekOfMonth, .day, .hour, .minute, .second], style))
                for (rule, zero) in zeros {
                    show("hms \(name) \(rule)", made([.hour, .minute, .second], style) { $0.zeroFormattingBehavior = zero })
                }
                for most in 1...2 {
                    show("hms \(name) at most \(most)", made([.hour, .minute, .second], style) { $0.maximumUnitCount = most })
                }
            }
            show("ms pad", made([.minute, .second], .positional) { $0.zeroFormattingBehavior = .pad })
            show("s full", made([.second], .full))
            let full = made([.hour, .minute], .full)
            print("components", full.string(from: DateComponents(minute: 90)) ?? "nil", full.string(from: DateComponents(hour: 1)) ?? "nil",
                  full.string(from: DateComponents()) ?? "nil", separator: " | ")
            let start = Date(timeIntervalSince1970: 1_790_000_000)
            print("dates", made([.year, .month, .day], .full).string(from: start, to: start.addingTimeInterval(40_000_000)) ?? "nil",
                  made([.year, .month, .day], .full).string(from: start.addingTimeInterval(40_000_000), to: start) ?? "nil", separator: " | ")
            for language in ["fr_FR", "de_DE", "ja_JP"] {
                for (name, style) in styles {
                    show("\(language) \(name)", made([.hour, .minute, .second], style) { $0.calendar?.locale = Locale(identifier: language) }, [0, 3661, 34890])
                }
            }
        }
    }
}
