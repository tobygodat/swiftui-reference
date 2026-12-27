import SwiftUI
enum Mode: String { case one, two }
enum Level: Int { case low = 1, high = 9 }

struct StorageTypes: View {
    @AppStorage("flag") private var flag = false
    @AppStorage("amount") private var amount = 1.5
    @AppStorage("name") private var name = "none"
    @AppStorage("mode") private var mode = Mode.one
    @AppStorage("level") private var level = Level.low
    @AppStorage("maybe") private var maybe: Int?
    @AppStorage("url") private var url = URL(string: "https://example.com/a")!
    @AppStorage("data") private var data = Data([1, 2])
    @AppStorage("flag", store: UserDefaults(suiteName: "reference.suite")) private var other = true
    @State private var raw = "unread"
    var body: some View {
        VStack {
            Text("\(flag) \(amount) \(name) \(mode.rawValue) \(level.rawValue) \(maybe.map { "\($0)" } ?? "nil")")
            Text("\(url.absoluteString) \(data.count) \(other)")
            Text("Raw \(raw)")
            Toggle("Flag", isOn: $flag)
            Button("Change") { flag = true; amount = 2.25; name = "Ann"; mode = .two; level = .high; maybe = 4; url = URL(string: "https://example.com/b")!; data = Data([9]) }
            Button("Read") {
                let d = UserDefaults.standard
                raw = ["flag", "amount", "name", "mode", "level", "maybe"].map { d.object(forKey: $0).map { "\($0)" } ?? "nil" }.joined(separator: " ")
            }
            Button("Clear") { maybe = nil; UserDefaults.standard.removeObject(forKey: "mode") }
            Button("Suite") { other = false }
            Button("Bad mode") { UserDefaults.standard.set("three", forKey: "mode"); UserDefaults.standard.set("yes", forKey: "flag") }
        }
    }
}
