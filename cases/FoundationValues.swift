import Foundation

func show(_ name: String, _ value: Any) { print("\(name): \(value)") }

print("# numbers")
for id in ["en_US", "de_DE", "fr_FR", "en_IN"] {
    let locale = Locale(identifier: id)
    show("\(id) number", 1_234_567.891.formatted(.number.locale(locale)))
    show("\(id) currency", Decimal(string: "1234.5")!.formatted(.currency(code: "EUR").locale(locale)))
    show("\(id) percent", 0.256.formatted(.percent.locale(locale)))
}
let us = Locale(identifier: "en_US")
for value in [0.5, 1.5, 2.5, -2.5] { show("\(value) rounded", value.formatted(.number.precision(.fractionLength(0)).locale(us))) }
show("compact", 1_234_567.formatted(.number.notation(.compactName).locale(us)))
show("significant", 0.001234.formatted(.number.precision(.significantDigits(2)).locale(us)))
show("bytes", Int64(1_536_000).formatted(.byteCount(style: .file).locale(us)))
show("list", ["a", "b", "c"].formatted(.list(type: .and).locale(us)))
show("two", ["a", "b"].formatted(.list(type: .or).locale(us)))
show("measurement", Measurement(value: 5, unit: UnitLength.kilometers).formatted(.measurement(width: .abbreviated, usage: .road).locale(us)))
show("%.2f", String(format: "%.2f %05d %x", 2.675, 42, 255))

print("# decimal")
show("0.1 + 0.2", Decimal(string: "0.1")! + Decimal(string: "0.2")!)
show("1 / 3", Decimal(1) / Decimal(3))
show("parsed", Decimal(string: "12abc") as Any)

print("# strings")
show("capitalized", "o'neill mcDONALD élan".capitalized)
show("sorted", ["b", "B", "a", "É", "e", "10", "9"].sorted { $0.localizedStandardCompare($1) == .orderedAscending })
show("range", "Straße".range(of: "STRASSE", options: .caseInsensitive) != nil)
show("folded", "Éclair".folding(options: [.diacriticInsensitive, .caseInsensitive], locale: us))
show("split", "a,,b,".components(separatedBy: ","))
show("percent", "a b/c?d=é&f".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "nil")

print("# URL")
for text in ["https://example.com/a/../b?q=1#f", "a b", "", "//host/path", "mailto:x@example.com"] {
    let url = URL(string: text)
    show(text, url.map { "\($0.absoluteString) host \($0.host() ?? "nil") path \($0.path()) standard \($0.standardized.absoluteString)" } ?? "nil")
}
show("append", URL(string: "https://example.com/a/")!.appending(path: "b c").absoluteString)

print("# JSON")
struct Item: Codable {
    var id = 1, price = 1.0, ratio = 0.1, big = 1e21
    var note: String?
    var at = Date(timeIntervalSince1970: 1_772_952_245.678)
    var link = URL(string: "https://example.com/a")!
    var data = Data([1, 2, 255])
}
let encoder = JSONEncoder()
encoder.outputFormatting = .sortedKeys
show("default", String(decoding: try encoder.encode(Item()), as: UTF8.self))
encoder.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
encoder.dateEncodingStrategy = .iso8601
encoder.keyEncodingStrategy = .convertToSnakeCase
show("pretty", String(decoding: try encoder.encode(["someKey": [Item()], "empty": []]), as: UTF8.self))
struct Strict: Decodable { var count: Int }
for text in ["{}", "{\"count\":null}", "{\"count\":\"1\"}", "{\"count\":1.0}", "{\"count\":1.5}", "[", "{\"count\":1,\"count\":2}"] {
    do { show(text, try JSONDecoder().decode(Strict.self, from: Data(text.utf8)).count) }
    catch let DecodingError.keyNotFound(key, _) { show(text, "keyNotFound \(key.stringValue)") }
    catch let DecodingError.typeMismatch(type, _) { show(text, "typeMismatch \(type)") }
    catch let DecodingError.valueNotFound(type, _) { show(text, "valueNotFound \(type)") }
    catch DecodingError.dataCorrupted { show(text, "dataCorrupted") }
}
