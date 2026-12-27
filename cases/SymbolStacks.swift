import SwiftUI

// The default spacing of stacks with a symbol inside: the size of the stack, and of each part alone.
@MainActor enum Printed { static var titles: Set<String> = [] }

/// Prints the size that iOS gives to its child when nobody proposes one.
struct Size: Layout {
    let title: String

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        MainActor.assumeIsolated {
            guard Printed.titles.insert(title).inserted, let view = subviews.first else { return }
            let size = view.sizeThatFits(.unspecified)
            print(title, String(format: "%.2f %.2f", size.width, size.height))
        }
        return CGSize(width: 10, height: 10)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {}
}

struct Parts0: View {
    var body: some View {
        Size(title: "star") { Image(systemName: "star") }
        Size(title: "bell") { Image(systemName: "bell.fill") }
        Size(title: "large star") { Image(systemName: "star").font(.largeTitle) }
        Size(title: "resizable") { Image(systemName: "star").resizable().frame(width: 30, height: 30) }
        Size(title: "framed") { Image(systemName: "star").frame(width: 30, height: 30) }
        Size(title: "text") { Text("Word") }
        Size(title: "title") { Text("Word").font(.title) }
        Size(title: "caption") { Text("Word").font(.caption) }
        Size(title: "box") { Rectangle().frame(width: 30, height: 30) }
    }
}

struct Parts1: View {
    var body: some View {
        Size(title: "button") { Button("Word") {} }
        Size(title: "label") { Label("Word", systemImage: "star") }
    }
}

struct Columns0: View {
    var body: some View {
        Size(title: "column star, star") { VStack { Image(systemName: "star"); Image(systemName: "star") } }
        Size(title: "column star, bell") { VStack { Image(systemName: "star"); Image(systemName: "bell.fill") } }
        Size(title: "column star, large star") { VStack { Image(systemName: "star"); Image(systemName: "star").font(.largeTitle) } }
        Size(title: "column star, resizable") { VStack { Image(systemName: "star"); Image(systemName: "star").resizable().frame(width: 30, height: 30) } }
        Size(title: "column star, framed") { VStack { Image(systemName: "star"); Image(systemName: "star").frame(width: 30, height: 30) } }
        Size(title: "column star, text") { VStack { Image(systemName: "star"); Text("Word") } }
        Size(title: "column star, title") { VStack { Image(systemName: "star"); Text("Word").font(.title) } }
        Size(title: "column star, caption") { VStack { Image(systemName: "star"); Text("Word").font(.caption) } }
        Size(title: "column star, box") { VStack { Image(systemName: "star"); Rectangle().frame(width: 30, height: 30) } }
    }
}

struct Columns1: View {
    var body: some View {
        Size(title: "column star, button") { VStack { Image(systemName: "star"); Button("Word") {} } }
        Size(title: "column star, label") { VStack { Image(systemName: "star"); Label("Word", systemImage: "star") } }
        Size(title: "column bell, star") { VStack { Image(systemName: "bell.fill"); Image(systemName: "star") } }
        Size(title: "column large star, star") { VStack { Image(systemName: "star").font(.largeTitle); Image(systemName: "star") } }
        Size(title: "column resizable, star") { VStack { Image(systemName: "star").resizable().frame(width: 30, height: 30); Image(systemName: "star") } }
        Size(title: "column framed, star") { VStack { Image(systemName: "star").frame(width: 30, height: 30); Image(systemName: "star") } }
        Size(title: "column text, star") { VStack { Text("Word"); Image(systemName: "star") } }
        Size(title: "column title, star") { VStack { Text("Word").font(.title); Image(systemName: "star") } }
        Size(title: "column caption, star") { VStack { Text("Word").font(.caption); Image(systemName: "star") } }
    }
}

struct Columns2: View {
    var body: some View {
        Size(title: "column box, star") { VStack { Rectangle().frame(width: 30, height: 30); Image(systemName: "star") } }
        Size(title: "column button, star") { VStack { Button("Word") {}; Image(systemName: "star") } }
        Size(title: "column label, star") { VStack { Label("Word", systemImage: "star"); Image(systemName: "star") } }
        Size(title: "column large star, title") { VStack { Image(systemName: "star").font(.largeTitle); Text("Word").font(.title) } }
        Size(title: "column title, large star") { VStack { Text("Word").font(.title); Image(systemName: "star").font(.largeTitle) } }
        Size(title: "column large star, text") { VStack { Image(systemName: "star").font(.largeTitle); Text("Word") } }
        Size(title: "column resizable, text") { VStack { Image(systemName: "star").resizable().frame(width: 30, height: 30); Text("Word") } }
        Size(title: "column text, resizable") { VStack { Text("Word"); Image(systemName: "star").resizable().frame(width: 30, height: 30) } }
        Size(title: "column framed, text") { VStack { Image(systemName: "star").frame(width: 30, height: 30); Text("Word") } }
    }
}

struct Columns3: View {
    var body: some View {
        Size(title: "column text, framed") { VStack { Text("Word"); Image(systemName: "star").frame(width: 30, height: 30) } }
        Size(title: "column text, text") { VStack { Text("Word"); Text("Word") } }
        Size(title: "column text, box") { VStack { Text("Word"); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box, text") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word") } }
        Size(title: "column label, label") { VStack { Label("Word", systemImage: "star"); Label("Word", systemImage: "star") } }
        Size(title: "column label, text") { VStack { Label("Word", systemImage: "star"); Text("Word") } }
        Size(title: "column text, label") { VStack { Text("Word"); Label("Word", systemImage: "star") } }
    }
}

struct Lines0: View {
    var body: some View {
        Size(title: "row star, star") { HStack { Image(systemName: "star"); Image(systemName: "star") } }
        Size(title: "row star, bell") { HStack { Image(systemName: "star"); Image(systemName: "bell.fill") } }
        Size(title: "row star, large star") { HStack { Image(systemName: "star"); Image(systemName: "star").font(.largeTitle) } }
        Size(title: "row star, resizable") { HStack { Image(systemName: "star"); Image(systemName: "star").resizable().frame(width: 30, height: 30) } }
        Size(title: "row star, framed") { HStack { Image(systemName: "star"); Image(systemName: "star").frame(width: 30, height: 30) } }
        Size(title: "row star, text") { HStack { Image(systemName: "star"); Text("Word") } }
        Size(title: "row star, title") { HStack { Image(systemName: "star"); Text("Word").font(.title) } }
        Size(title: "row star, caption") { HStack { Image(systemName: "star"); Text("Word").font(.caption) } }
        Size(title: "row star, box") { HStack { Image(systemName: "star"); Rectangle().frame(width: 30, height: 30) } }
    }
}

struct Lines1: View {
    var body: some View {
        Size(title: "row star, button") { HStack { Image(systemName: "star"); Button("Word") {} } }
        Size(title: "row star, label") { HStack { Image(systemName: "star"); Label("Word", systemImage: "star") } }
        Size(title: "row bell, star") { HStack { Image(systemName: "bell.fill"); Image(systemName: "star") } }
        Size(title: "row large star, star") { HStack { Image(systemName: "star").font(.largeTitle); Image(systemName: "star") } }
        Size(title: "row resizable, star") { HStack { Image(systemName: "star").resizable().frame(width: 30, height: 30); Image(systemName: "star") } }
        Size(title: "row framed, star") { HStack { Image(systemName: "star").frame(width: 30, height: 30); Image(systemName: "star") } }
        Size(title: "row text, star") { HStack { Text("Word"); Image(systemName: "star") } }
        Size(title: "row title, star") { HStack { Text("Word").font(.title); Image(systemName: "star") } }
        Size(title: "row caption, star") { HStack { Text("Word").font(.caption); Image(systemName: "star") } }
    }
}

struct Lines2: View {
    var body: some View {
        Size(title: "row box, star") { HStack { Rectangle().frame(width: 30, height: 30); Image(systemName: "star") } }
        Size(title: "row button, star") { HStack { Button("Word") {}; Image(systemName: "star") } }
        Size(title: "row label, star") { HStack { Label("Word", systemImage: "star"); Image(systemName: "star") } }
    }
}

@main struct SymbolStacks: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 0) {
                Text("Stacks")
                ZStack { Parts0(); Parts1(); Columns0(); Columns1(); Columns2(); Columns3(); Lines0(); Lines1(); Lines2() }.accessibilityHidden(true)
            }
        }
    }
}
