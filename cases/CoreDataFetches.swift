import CoreData
import SwiftUI

@objc(Task1) final class Item: NSManagedObject, Identifiable {
    @NSManaged var name: String
    @NSManaged var count: Int64
    @NSManaged var kind: String
}

@MainActor let container: NSPersistentContainer = {
    func attribute(_ name: String, _ type: NSAttributeDescription.AttributeType, _ value: Any) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.type = type
        attribute.defaultValue = value
        return attribute
    }
    let entity = NSEntityDescription()
    entity.name = "Item"
    entity.managedObjectClassName = "Task1"
    entity.properties = [attribute("name", .string, ""), attribute("count", .integer64, 0), attribute("kind", .string, "even")]
    let model = NSManagedObjectModel()
    model.entities = [entity]
    let container = NSPersistentContainer(name: "Items", managedObjectModel: model)
    container.persistentStoreDescriptions[0].url = URL(filePath: "/dev/null")
    container.loadPersistentStores { _, error in print("loaded, error \(error as Any)") }
    container.viewContext.automaticallyMergesChangesFromParent = true
    return container
}()

struct ItemRow: View {
    @ObservedObject var item: Item
    var body: some View { Text(verbatim: "watched \(item.name) \(item.count)") }
}

struct Names: View {
    @FetchRequest private var items: FetchedResults<Item>
    init(above: Int) {
        _items = FetchRequest(sortDescriptors: [SortDescriptor(\.name)], predicate: NSPredicate(format: "count > %d", above))
    }
    var body: some View { Text(verbatim: "from init: \(items.map(\.name).joined(separator: ","))") }
}

struct Screen: View {
    @Environment(\.managedObjectContext) private var context
    @FetchRequest(sortDescriptors: [SortDescriptor(\.name)]) private var items: FetchedResults<Item>
    @SectionedFetchRequest(sectionIdentifier: \.kind, sortDescriptors: [SortDescriptor(\.kind), SortDescriptor(\.name)]) private var parts: SectionedFetchResults<String, Item>
    @State private var above = 1
    @State private var made = 0

    var body: some View {
        VStack {
            Text(verbatim: "plain: \(items.map { "\($0.name)\($0.count)" }.joined(separator: ","))")
            Text(verbatim: "parts: \(parts.map { "\($0.id)=\($0.map(\.name).joined(separator: "+"))" }.joined(separator: " "))")
            Names(above: above)
            ForEach(items) { item in
                HStack { ItemRow(item: item); Text(verbatim: "read \(item.name) \(item.count)") }
            }
            HStack {
                Button("Add") {
                    made += 1
                    let item = Item(context: context)
                    item.name = "n\(made)"; item.count = Int64(made); item.kind = made % 2 == 0 ? "even" : "odd"
                }
                Button("Raise first") { items.first?.count += 10 }
                Button("Above 2") { above = 2 }
                Button("Delete first") { if let first = items.first { context.delete(first) } }
            }
            HStack {
                Button("Save") { do { try context.save(); print("saved") } catch { print("save failed") } }
                Button("Roll back") { context.rollback() }
                Button("Only odd") { items.nsPredicate = NSPredicate(format: "kind == 'odd'") }
                Button("All") { items.nsPredicate = nil }
                Button("Backwards") { items.sortDescriptors = [SortDescriptor(\.name, order: .reverse)] }
            }
            Button("Behind") {
                container.performBackgroundTask { other in
                    let item = NSEntityDescription.insertNewObject(forEntityName: "Item", into: other) as! Item
                    item.name = "behind"; item.count = 5
                    try! other.save()
                }
            }
        }
    }
}

/// `@FetchRequest` and `@SectionedFetchRequest` as objects are added, changed, saved and rolled back.
struct CoreDataFetches: View {
    var body: some View { Screen().environment(\.managedObjectContext, container.viewContext) }
}
