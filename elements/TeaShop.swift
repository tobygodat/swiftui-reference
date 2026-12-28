import SwiftUI

/// A tea shop with one of most controls, so that a UI test can record what XCUITest says about each. See elements.py.
@main struct TeaShop: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                Teas().tabItem { Label("Teas", systemImage: "leaf") }
                Order().tabItem { Label("Order", systemImage: "cart") }
                More().tabItem { Label("More", systemImage: "ellipsis") }
            }
        }
    }
}

struct Teas: View {
    @State private var teas = ["Assam", "Ceylon", "Darjeeling"]
    @State private var leaving: String?
    @State private var adding = false
    @State private var name = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section("Black") {
                    ForEach(teas, id: \.self) { tea in
                        NavigationLink {
                            VStack {
                                Text("About \(tea)").accessibilityIdentifier("about")
                                Button("Brew") {}
                                Groups()
                            }
                            .navigationTitle(tea)
                            .toolbar { Button("Edit") {} }
                        } label: {
                            HStack {
                                Image(systemName: "leaf")
                                VStack(alignment: .leading) { Text(tea); Text("Loose") }
                            }
                        }
                        .swipeActions { Button("Delete", role: .destructive) { leaving = tea } }
                    }
                }
                Section {
                    Text("Plain row")
                    Button("Button row") {}
                    HStack { Text("Left"); Spacer(); Text("Right") }
                    Label("Labelled row", systemImage: "star").accessibilityIdentifier("labelled")
                } header: { Text("Others") } footer: { Text("Foot") }
            }
            .navigationTitle("Teas")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { EditButton() }
                ToolbarItem(placement: .topBarTrailing) { Button { adding = true } label: { Label("Add", systemImage: "plus") } }
                ToolbarItem(placement: .topBarTrailing) { Button { } label: { Image(systemName: "gear") } }
            }
            .alert("Delete Tea?", isPresented: .constant(leaving != nil)) {
                Button("Delete", role: .destructive) { teas.removeAll { $0 == leaving }; leaving = nil }
                Button("Cancel", role: .cancel) { leaving = nil }
            } message: { Text("It cannot come back.") }
            .sheet(isPresented: $adding) {
                NavigationStack {
                    Form { TextField("Name", text: $name).focused($focused) }
                        .safeAreaInset(edge: .bottom) { Button("Add") { name += " twice" } }
                        .navigationTitle("New Tea")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { adding = false } }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Save") { teas.append(name); name = ""; adding = false }.disabled(name.isEmpty)
                            }
                        }
                        .onAppear { focused = true }
                }
            }
        }
    }
}

struct Order: View {
    @State private var name = ""
    @State private var full = "Green"
    @State private var code = ""
    @State private var notes = "Note"
    @State private var gift = false
    @State private var size = "Small"
    @State private var way = "Hot"
    @State private var count = 1
    @State private var warmth = 0.5
    @State private var day = Date(timeIntervalSince1970: 1_790_300_000)
    @State private var color = Color.red
    let sizes = ["Small", "Large"], ways = ["Hot", "Iced"]

    var body: some View {
        NavigationStack {
            Form {
                TextField("Customer", text: $name)
                TextField("Kind", text: $full).accessibilityIdentifier("kind")
                SecureField("Code", text: $code)
                Toggle("Gift", isOn: $gift)
                Picker("Size", selection: $size) { ForEach(sizes, id: \.self) { Text($0) } }
                Picker("Way", selection: $way) { ForEach(ways, id: \.self) { Text($0) } }.pickerStyle(.segmented)
                Stepper("Cups: \(count)", value: $count)
                Slider(value: $warmth) { Text("Warmth") }
                DatePicker("Day", selection: $day, displayedComponents: .date).accessibilityIdentifier("day")
                ColorPicker("Color", selection: $color)
                TextEditor(text: $notes).accessibilityIdentifier("notes")
                Button("Send") {}.disabled(true)
            }
            .navigationTitle("Order").navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct More: View {
    @State private var asking = false
    @State private var covering = false
    @State private var warning = false
    @State private var said = "Quiet"
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text(said).accessibilityIdentifier("said")
                Image(systemName: "star.fill")
                Image(systemName: "heart").accessibilityLabel("Favourite")
                Button { said = "Card" } label: { HStack { Image(systemName: "cup.and.saucer"); VStack { Text("Card"); Text("Four cups") } } }
                Button { said = "Named" } label: { Text("Shown") }.accessibilityLabel("Spoken").accessibilityIdentifier("named")
                Text("Tapped text").onTapGesture { said = "Tapped" }
                VStack { Text("One"); Text("Two") }.accessibilityIdentifier("stack")
                VStack { Text("Three"); Text("Four") }.accessibilityElement(children: .combine)
                Circle().frame(width: 20, height: 20).accessibilityIdentifier("dot")
                Link("Shop", destination: URL(string: "https://example.com")!)
                ProgressView(value: 0.5)
                ProgressView()
                Menu("Menu") { Button("First") { said = "First" }; Button("Second") {} }
                Button("Ask") { asking = true }
                    .confirmationDialog("Which tea?", isPresented: $asking, titleVisibility: .visible) { Button("Black") {}; Button("White") {} }
                Button("Cover") { covering = true }
                    .alert("Out of tea", isPresented: $warning) { Button("OK") { said = "OK" } }
                Button("Warn") { warning = true }
                ForEach(1..<60) { Text("Line \($0)") }
            }
        }
        .fullScreenCover(isPresented: $covering) { Button("Uncover") { covering = false } }
    }
}

/// Views that are read out as one, or as a group.
struct Groups: View {
    var body: some View {
        VStack {
            HStack { Image(systemName: "leaf"); Text("Joined"); Text("Texts") }.accessibilityElement(children: .combine).accessibilityIdentifier("joined")
            HStack { Text("Joined"); Button("Button") {} }.accessibilityElement(children: .combine).accessibilityIdentifier("joinedButton")
            HStack { Text("Joined"); Text("Named") }.accessibilityElement(children: .combine).accessibilityLabel("Named together")
            HStack { Text("Held"); Text("Texts") }.accessibilityElement(children: .contain).accessibilityIdentifier("held").accessibilityLabel("Holder")
            HStack { Text("Left"); Text("Out") }.accessibilityElement(children: .ignore).accessibilityLabel("Ignored").accessibilityValue("3")
            HStack { Text("Left"); Text("Out") }.accessibilityElement().accessibilityIdentifier("unnamed")
            HStack { Text("Only"); Text("Label") }.accessibilityLabel("Said")
            Text("Hidden").accessibilityHidden(true)
            Text("Header").accessibilityAddTraits(.isHeader)
            Text("Traits").accessibilityAddTraits(.isButton)
            Button { } label: { Image(systemName: "gear"); Text("Two") }.accessibilityElement(children: .combine)
        }
    }
}
