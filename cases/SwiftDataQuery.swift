import SwiftData
import SwiftUI

@Model final class Job {
    var name: String
    var rank: Int
    init(_ name: String, rank: Int) { self.name = name; self.rank = rank }
}

struct Jobs: View {
    @Query(sort: \Job.rank) private var all: [Job]
    @Query(filter: #Predicate<Job> { $0.rank > 5 }) private var high: [Job]
    @Environment(\.modelContext) private var context

    var body: some View {
        let _ = print("body, all \(all.map(\.name)), high \(high.count)")
        VStack {
            Text("All \(all.map(\.name).joined(separator: ","))")
            Text("High \(high.count)")
            Button("Insert") { context.insert(Job("t\(all.count)", rank: 10 - all.count)) }
            Button("Raise last rank") { all.first?.rank = 20 }
            Button("Rename") { all.first?.name = "renamed" }
            Button("Delete first") { if let first = all.first { context.delete(first) } }
            Button("Roll back") { context.rollback() }
            Button("Save") { try? context.save() }
        }
    }
}

struct SwiftDataQuery: View {
    var body: some View { Jobs().modelContainer(for: Job.self, inMemory: true) }
}
