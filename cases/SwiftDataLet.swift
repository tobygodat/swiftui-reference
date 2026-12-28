import Foundation
import SwiftData

enum Shade: String, Codable { case light, dark }

@Model final class Card {
    @Attribute(.unique) let number: Int
    let title: String
    var hint: String?
    let shade: Shade
    var stars = 0
    init(_ number: Int, _ title: String, hint: String? = nil, shade: Shade = .light) {
        self.number = number
        self.title = title
        self.hint = hint
        self.shade = shade
    }
}

let place = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).store")
let schema = Schema([Card.self])
for entity in schema.entities {
    print("\(entity.name): \(entity.attributes.map { "\($0.name) \($0.isOptional) \($0.isUnique)" }.sorted())")
}
func cards(_ context: ModelContext) throws -> [String] {
    try context.fetch(FetchDescriptor<Card>()).map { "\($0.number) \($0.title) \($0.hint ?? "nil") \($0.shade) \($0.stars)" }.sorted()
}

do {
    let container = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: place))
    let context = ModelContext(container)
    let first = Card(1, "one", hint: "h", shade: .dark), second = Card(2, "two")
    context.insert(first)
    context.insert(second)
    second.stars = 4
    print("before saving \(try cards(context))")
    try context.save()
    print("same context \(try cards(context))")
    print("another context \(try cards(ModelContext(container)))")
    print("number above 1 \(try context.fetch(FetchDescriptor<Card>(predicate: #Predicate { $0.number > 1 })).map(\.title))")
    print("title two \(try context.fetch(FetchDescriptor<Card>(predicate: #Predicate { $0.title == "two" })).map(\.number))")
    context.insert(Card(1, "one again"))
    try context.save()
    print("same number again \(try cards(ModelContext(container)))")
}
do {
    let container = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: place))
    print("opened again \(try cards(ModelContext(container)))")
}
