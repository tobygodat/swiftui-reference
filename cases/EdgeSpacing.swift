import SwiftUI

// The default gap of a VStack beside padded views, stacks, rows, layers and controls: the size of the stack, and of each part alone.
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

struct Part0: View {
    var body: some View {
        Size(title: "text") { Text("Word") }
        Size(title: "box") { Rectangle().frame(width: 30, height: 30) }
        Size(title: "padded") { Text("Word").padding() }
        Size(title: "padded sides") { Text("Word").padding(.horizontal) }
        Size(title: "padded bottom") { Text("Word").padding(.bottom) }
        Size(title: "padded zero") { Text("Word").padding(0) }
        Size(title: "padded stack") { VStack { Text("Word"); Button("Word") {} }.padding() }
        Size(title: "text over box") { VStack { Text("Word"); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "box over text") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word") } }
    }
}

struct Part1: View {
    var body: some View {
        Size(title: "row of texts") { HStack { Text("Word"); Text("Word") } }
        Size(title: "row text, box") { HStack { Text("Word"); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "row box, text") { HStack { Rectangle().frame(width: 30, height: 30); Text("Word") } }
        Size(title: "row text, star") { HStack { Text("Word"); Image(systemName: "star") } }
        Size(title: "row star, box") { HStack { Image(systemName: "star"); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "layers text, box") { ZStack { Text("Word"); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "layers of text") { ZStack { Text("Word") } }
        Size(title: "text with height") { Text("Word").frame(height: 40) }
        Size(title: "text with width") { Text("Word").frame(width: 80) }
    }
}

struct Part2: View {
    var body: some View {
        Size(title: "text with background") { Text("Word").background(Color.red) }
        Size(title: "padded star") { Image(systemName: "star").padding() }
        Size(title: "toggle") { Toggle("Word", isOn: .constant(true)).fixedSize() }
        Size(title: "field") { TextField("Word", text: .constant("")).frame(width: 80) }
        Size(title: "bordered") { Button("Word") {}.buttonStyle(.bordered) }
        Size(title: "stack with spacer") { VStack { Text("Word"); Spacer(minLength: 0) } }
        Size(title: "offset text") { Text("Word").offset(y: 5) }
        Size(title: "bordered text") { Text("Word").border(.red) }
        Size(title: "column padded | text") { VStack { Text("Word").padding(); Text("Word") } }
    }
}

struct Part3: View {
    var body: some View {
        Size(title: "column text | padded") { VStack { Text("Word"); Text("Word").padding() } }
        Size(title: "column padded | box") { VStack { Text("Word").padding(); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | padded") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word").padding() } }
        Size(title: "column padded sides | text") { VStack { Text("Word").padding(.horizontal); Text("Word") } }
        Size(title: "column text | padded sides") { VStack { Text("Word"); Text("Word").padding(.horizontal) } }
        Size(title: "column padded sides | box") { VStack { Text("Word").padding(.horizontal); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | padded sides") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word").padding(.horizontal) } }
        Size(title: "column padded bottom | text") { VStack { Text("Word").padding(.bottom); Text("Word") } }
        Size(title: "column text | padded bottom") { VStack { Text("Word"); Text("Word").padding(.bottom) } }
    }
}

struct Part4: View {
    var body: some View {
        Size(title: "column padded bottom | box") { VStack { Text("Word").padding(.bottom); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | padded bottom") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word").padding(.bottom) } }
        Size(title: "column padded zero | text") { VStack { Text("Word").padding(0); Text("Word") } }
        Size(title: "column text | padded zero") { VStack { Text("Word"); Text("Word").padding(0) } }
        Size(title: "column padded zero | box") { VStack { Text("Word").padding(0); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | padded zero") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word").padding(0) } }
        Size(title: "column padded stack | text") { VStack { VStack { Text("Word"); Button("Word") {} }.padding(); Text("Word") } }
        Size(title: "column text | padded stack") { VStack { Text("Word"); VStack { Text("Word"); Button("Word") {} }.padding() } }
        Size(title: "column padded stack | box") { VStack { VStack { Text("Word"); Button("Word") {} }.padding(); Rectangle().frame(width: 30, height: 30) } }
    }
}

struct Part5: View {
    var body: some View {
        Size(title: "column box | padded stack") { VStack { Rectangle().frame(width: 30, height: 30); VStack { Text("Word"); Button("Word") {} }.padding() } }
        Size(title: "column text over box | text") { VStack { VStack { Text("Word"); Rectangle().frame(width: 30, height: 30) }; Text("Word") } }
        Size(title: "column text | text over box") { VStack { Text("Word"); VStack { Text("Word"); Rectangle().frame(width: 30, height: 30) } } }
        Size(title: "column text over box | box") { VStack { VStack { Text("Word"); Rectangle().frame(width: 30, height: 30) }; Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | text over box") { VStack { Rectangle().frame(width: 30, height: 30); VStack { Text("Word"); Rectangle().frame(width: 30, height: 30) } } }
        Size(title: "column box over text | text") { VStack { VStack { Rectangle().frame(width: 30, height: 30); Text("Word") }; Text("Word") } }
        Size(title: "column text | box over text") { VStack { Text("Word"); VStack { Rectangle().frame(width: 30, height: 30); Text("Word") } } }
        Size(title: "column box over text | box") { VStack { VStack { Rectangle().frame(width: 30, height: 30); Text("Word") }; Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | box over text") { VStack { Rectangle().frame(width: 30, height: 30); VStack { Rectangle().frame(width: 30, height: 30); Text("Word") } } }
    }
}

struct Part6: View {
    var body: some View {
        Size(title: "column row of texts | text") { VStack { HStack { Text("Word"); Text("Word") }; Text("Word") } }
        Size(title: "column text | row of texts") { VStack { Text("Word"); HStack { Text("Word"); Text("Word") } } }
        Size(title: "column row of texts | box") { VStack { HStack { Text("Word"); Text("Word") }; Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | row of texts") { VStack { Rectangle().frame(width: 30, height: 30); HStack { Text("Word"); Text("Word") } } }
        Size(title: "column row text, box | text") { VStack { HStack { Text("Word"); Rectangle().frame(width: 30, height: 30) }; Text("Word") } }
        Size(title: "column text | row text, box") { VStack { Text("Word"); HStack { Text("Word"); Rectangle().frame(width: 30, height: 30) } } }
        Size(title: "column row text, box | box") { VStack { HStack { Text("Word"); Rectangle().frame(width: 30, height: 30) }; Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | row text, box") { VStack { Rectangle().frame(width: 30, height: 30); HStack { Text("Word"); Rectangle().frame(width: 30, height: 30) } } }
        Size(title: "column row box, text | text") { VStack { HStack { Rectangle().frame(width: 30, height: 30); Text("Word") }; Text("Word") } }
    }
}

struct Part7: View {
    var body: some View {
        Size(title: "column text | row box, text") { VStack { Text("Word"); HStack { Rectangle().frame(width: 30, height: 30); Text("Word") } } }
        Size(title: "column row box, text | box") { VStack { HStack { Rectangle().frame(width: 30, height: 30); Text("Word") }; Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | row box, text") { VStack { Rectangle().frame(width: 30, height: 30); HStack { Rectangle().frame(width: 30, height: 30); Text("Word") } } }
        Size(title: "column row text, star | text") { VStack { HStack { Text("Word"); Image(systemName: "star") }; Text("Word") } }
        Size(title: "column text | row text, star") { VStack { Text("Word"); HStack { Text("Word"); Image(systemName: "star") } } }
        Size(title: "column row text, star | box") { VStack { HStack { Text("Word"); Image(systemName: "star") }; Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | row text, star") { VStack { Rectangle().frame(width: 30, height: 30); HStack { Text("Word"); Image(systemName: "star") } } }
        Size(title: "column row star, box | text") { VStack { HStack { Image(systemName: "star"); Rectangle().frame(width: 30, height: 30) }; Text("Word") } }
        Size(title: "column text | row star, box") { VStack { Text("Word"); HStack { Image(systemName: "star"); Rectangle().frame(width: 30, height: 30) } } }
    }
}

struct Part8: View {
    var body: some View {
        Size(title: "column row star, box | box") { VStack { HStack { Image(systemName: "star"); Rectangle().frame(width: 30, height: 30) }; Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | row star, box") { VStack { Rectangle().frame(width: 30, height: 30); HStack { Image(systemName: "star"); Rectangle().frame(width: 30, height: 30) } } }
        Size(title: "column layers text, box | text") { VStack { ZStack { Text("Word"); Rectangle().frame(width: 30, height: 30) }; Text("Word") } }
        Size(title: "column text | layers text, box") { VStack { Text("Word"); ZStack { Text("Word"); Rectangle().frame(width: 30, height: 30) } } }
        Size(title: "column layers text, box | box") { VStack { ZStack { Text("Word"); Rectangle().frame(width: 30, height: 30) }; Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | layers text, box") { VStack { Rectangle().frame(width: 30, height: 30); ZStack { Text("Word"); Rectangle().frame(width: 30, height: 30) } } }
        Size(title: "column layers of text | text") { VStack { ZStack { Text("Word") }; Text("Word") } }
        Size(title: "column text | layers of text") { VStack { Text("Word"); ZStack { Text("Word") } } }
        Size(title: "column layers of text | box") { VStack { ZStack { Text("Word") }; Rectangle().frame(width: 30, height: 30) } }
    }
}

struct Part9: View {
    var body: some View {
        Size(title: "column box | layers of text") { VStack { Rectangle().frame(width: 30, height: 30); ZStack { Text("Word") } } }
        Size(title: "column text with height | text") { VStack { Text("Word").frame(height: 40); Text("Word") } }
        Size(title: "column text | text with height") { VStack { Text("Word"); Text("Word").frame(height: 40) } }
        Size(title: "column text with height | box") { VStack { Text("Word").frame(height: 40); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | text with height") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word").frame(height: 40) } }
        Size(title: "column text with width | text") { VStack { Text("Word").frame(width: 80); Text("Word") } }
        Size(title: "column text | text with width") { VStack { Text("Word"); Text("Word").frame(width: 80) } }
        Size(title: "column text with width | box") { VStack { Text("Word").frame(width: 80); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | text with width") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word").frame(width: 80) } }
    }
}

struct Part10: View {
    var body: some View {
        Size(title: "column text with background | text") { VStack { Text("Word").background(Color.red); Text("Word") } }
        Size(title: "column text | text with background") { VStack { Text("Word"); Text("Word").background(Color.red) } }
        Size(title: "column text with background | box") { VStack { Text("Word").background(Color.red); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | text with background") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word").background(Color.red) } }
        Size(title: "column padded star | text") { VStack { Image(systemName: "star").padding(); Text("Word") } }
        Size(title: "column text | padded star") { VStack { Text("Word"); Image(systemName: "star").padding() } }
        Size(title: "column padded star | box") { VStack { Image(systemName: "star").padding(); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | padded star") { VStack { Rectangle().frame(width: 30, height: 30); Image(systemName: "star").padding() } }
        Size(title: "column toggle | text") { VStack { Toggle("Word", isOn: .constant(true)).fixedSize(); Text("Word") } }
    }
}

struct Part11: View {
    var body: some View {
        Size(title: "column text | toggle") { VStack { Text("Word"); Toggle("Word", isOn: .constant(true)).fixedSize() } }
        Size(title: "column toggle | box") { VStack { Toggle("Word", isOn: .constant(true)).fixedSize(); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | toggle") { VStack { Rectangle().frame(width: 30, height: 30); Toggle("Word", isOn: .constant(true)).fixedSize() } }
        Size(title: "column field | text") { VStack { TextField("Word", text: .constant("")).frame(width: 80); Text("Word") } }
        Size(title: "column text | field") { VStack { Text("Word"); TextField("Word", text: .constant("")).frame(width: 80) } }
        Size(title: "column field | box") { VStack { TextField("Word", text: .constant("")).frame(width: 80); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | field") { VStack { Rectangle().frame(width: 30, height: 30); TextField("Word", text: .constant("")).frame(width: 80) } }
        Size(title: "column bordered | text") { VStack { Button("Word") {}.buttonStyle(.bordered); Text("Word") } }
        Size(title: "column text | bordered") { VStack { Text("Word"); Button("Word") {}.buttonStyle(.bordered) } }
    }
}

struct Part12: View {
    var body: some View {
        Size(title: "column bordered | box") { VStack { Button("Word") {}.buttonStyle(.bordered); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | bordered") { VStack { Rectangle().frame(width: 30, height: 30); Button("Word") {}.buttonStyle(.bordered) } }
        Size(title: "column stack with spacer | text") { VStack { VStack { Text("Word"); Spacer(minLength: 0) }; Text("Word") } }
        Size(title: "column text | stack with spacer") { VStack { Text("Word"); VStack { Text("Word"); Spacer(minLength: 0) } } }
        Size(title: "column stack with spacer | box") { VStack { VStack { Text("Word"); Spacer(minLength: 0) }; Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | stack with spacer") { VStack { Rectangle().frame(width: 30, height: 30); VStack { Text("Word"); Spacer(minLength: 0) } } }
        Size(title: "column offset text | text") { VStack { Text("Word").offset(y: 5); Text("Word") } }
        Size(title: "column text | offset text") { VStack { Text("Word"); Text("Word").offset(y: 5) } }
        Size(title: "column offset text | box") { VStack { Text("Word").offset(y: 5); Rectangle().frame(width: 30, height: 30) } }
    }
}

struct Part13: View {
    var body: some View {
        Size(title: "column box | offset text") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word").offset(y: 5) } }
        Size(title: "column bordered text | text") { VStack { Text("Word").border(.red); Text("Word") } }
        Size(title: "column text | bordered text") { VStack { Text("Word"); Text("Word").border(.red) } }
        Size(title: "column bordered text | box") { VStack { Text("Word").border(.red); Rectangle().frame(width: 30, height: 30) } }
        Size(title: "column box | bordered text") { VStack { Rectangle().frame(width: 30, height: 30); Text("Word").border(.red) } }
    }
}

@main struct EdgeSpacing: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 0) {
                Text("Edges")
                ZStack { Group { Part0(); Part1(); Part2(); Part3(); Part4(); Part5(); Part6(); Part7(); Part8(); Part9() }; Group { Part10(); Part11(); Part12(); Part13() } }.accessibilityHidden(true)
            }
        }
    }
}
