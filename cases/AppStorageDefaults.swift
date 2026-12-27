import SwiftUI

struct Reader: View {
    @AppStorage("score") private var score = 99
    var body: some View {
        let _ = print("Reader.body \(score)")
        Text("Reader \(score)")
    }
}

struct Other: View {
    var body: some View {
        let _ = print("Other.body")
        Text("Other")
    }
}

struct AppStorageDefaults: View {
    @AppStorage("score") private var score = 7
    @AppStorage("name") private var name: String?
    @State private var stored = "unread"

    var body: some View {
        VStack {
            Text("Score \(score)")
            Text("Name \(name ?? "nil")")
            Reader()
            Other()
            Text("Stored \(stored)")
            Button("Read") { stored = UserDefaults.standard.object(forKey: "score").map { "\($0)" } ?? "nil" }
            Button("Add") { score += 1 }
            Button("Set directly") { UserDefaults.standard.set(50, forKey: "score") }
            Button("Set text") { UserDefaults.standard.set("12", forKey: "score") }
            Button("Set word") { UserDefaults.standard.set("many", forKey: "score") }
            Button("Remove") { UserDefaults.standard.removeObject(forKey: "score") }
            Button("Name") { name = "set" }
            Button("No name") { name = nil }
        }
    }
}
