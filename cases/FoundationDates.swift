import Foundation

let gmt = TimeZone(identifier: "GMT")!, newYork = TimeZone(identifier: "America/New_York")!
let date = Date(timeIntervalSince1970: 1_772_952_245.678)

func show(_ name: String, _ value: Any) { print("\(name): \(value)") }

print("# formatted")
for id in ["en_US", "en_GB", "de_DE", "ja_JP", "ar_EG"] {
    var style = Date.FormatStyle(date: .long, time: .standard, locale: Locale(identifier: id), timeZone: newYork)
    show(id, date.formatted(style))
    style = Date.FormatStyle(date: .numeric, time: .shortened, locale: Locale(identifier: id), timeZone: gmt)
    show(id, date.formatted(style))
}
var short = Date.FormatStyle(locale: Locale(identifier: "en_US"), timeZone: gmt)
show("weekday month day", date.formatted(short.weekday(.wide).month(.abbreviated).day()))

print("# DateFormatter")
let formatter = DateFormatter()
formatter.locale = Locale(identifier: "en_US_POSIX")
formatter.timeZone = newYork
for pattern in ["yyyy-MM-dd'T'HH:mm:ssZ", "EEE, d MMM yyyy h:mm a zzz", "D w e", "yyyy-MM-dd HH:mm:ss.SSS"] {
    formatter.dateFormat = pattern
    show(pattern, formatter.string(from: date))
}
formatter.dateFormat = "yyyy-MM-dd HH:mm"
show("missing hour", formatter.date(from: "2026-03-08 02:30").map { "\($0.timeIntervalSince1970)" } ?? "nil")
show("invalid day", formatter.date(from: "2026-02-30 10:00").map { "\($0.timeIntervalSince1970)" } ?? "nil")

print("# ISO 8601")
show("default", date.ISO8601Format())
show("fractional", date.ISO8601Format(.iso8601(timeZone: newYork, includingFractionalSeconds: true)))

print("# calendar")
var calendar = Calendar(identifier: .gregorian)
calendar.timeZone = newYork
calendar.locale = Locale(identifier: "en_US")
let before = calendar.date(from: DateComponents(year: 2026, month: 3, day: 7, hour: 2, minute: 30))!
let next = calendar.date(byAdding: .day, value: 1, to: before)!
show("a day later across the clock change", next.timeIntervalSince(before))
show("start of day", calendar.startOfDay(for: next).timeIntervalSince1970)
let january = calendar.date(from: DateComponents(year: 2026, month: 1, day: 31))!
show("a month after 31 January", calendar.dateComponents([.month, .day], from: calendar.date(byAdding: .month, value: 1, to: january)!))
let span = calendar.dateComponents([.year, .month, .day], from: january, to: calendar.date(from: DateComponents(year: 2027, month: 3, day: 1))!)
show("span", "\(span.year!) \(span.month!) \(span.day!)")
show("week of 1 January 2027", calendar.component(.weekOfYear, from: calendar.date(from: DateComponents(year: 2027, month: 1, day: 1))!))
show("30 February", calendar.date(from: DateComponents(year: 2026, month: 2, day: 30))!.timeIntervalSince1970)

print("# relative and durations")
let relative = RelativeDateTimeFormatter()
relative.locale = Locale(identifier: "en_US")
for seconds in [-86_400.0, -3_600, -59, 0, 90, 604_800] { show("\(seconds)", relative.localizedString(fromTimeInterval: seconds)) }
show("duration", Duration.seconds(3_725).formatted(.time(pattern: .hourMinuteSecond)))
show("units", Duration.seconds(3_725).formatted(.units(allowed: [.hours, .minutes], width: .wide).locale(Locale(identifier: "en_US"))))
show("range", (date..<date.addingTimeInterval(7_200)).formatted(Date.IntervalFormatStyle(date: .abbreviated, time: .shortened, locale: Locale(identifier: "en_US"), timeZone: gmt)))
