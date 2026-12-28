import SwiftUI

struct Mark: View {
    let name: String
    var width: CGFloat? = nil
    var height: CGFloat? = nil
    init(_ name: String, _ width: CGFloat? = nil, _ height: CGFloat? = nil) { (self.name, self.width, self.height) = (name, width, height) }
    var body: some View {
        Rectangle().fill(.orange).frame(width: width, height: height).accessibilityElement().accessibilityLabel(name)
    }
}

struct Room: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let insets = proxy.safeAreaInsets
            Mark("\(name) \(Int(proxy.size.width))x\(Int(proxy.size.height)) in \(Int(insets.top)) \(Int(insets.leading)) \(Int(insets.bottom)) \(Int(insets.trailing))")
        }
    }
}

struct Insets: View {
    @State private var page = 0
    @State private var isOpen = false
    let names = ["greedy", "spaced", "zero", "small", "top", "sides", "aligned", "nested", "empty", "scroll", "list", "ignoring", "titled", "tabs", "hidden tabs", "wide bar", "text bar"]

    var body: some View {
        screen.overlay(alignment: .topLeading) {
            Button("Next \(names[page])") { page += 1 }.font(.caption2).padding(.leading, 8)
        }
    }

    @ViewBuilder private var screen: some View {
        switch names[page] {
        case "greedy": Room(name: "greedy").safeAreaInset(edge: .bottom) { Mark("bar", nil, 50) }
        case "spaced": Room(name: "spaced").safeAreaInset(edge: .bottom, spacing: 20) { Mark("bar", nil, 50) }
        case "zero": Room(name: "zero").safeAreaInset(edge: .bottom, spacing: 0) { Mark("bar", nil, 50) }
        case "small": Mark("small", 100, 60).safeAreaInset(edge: .bottom) { Mark("bar", 180, 50) }
        case "top": Room(name: "top").safeAreaInset(edge: .top) { Mark("bar", nil, 50) }
        case "sides":
            Room(name: "sides").safeAreaInset(edge: .leading) { Mark("left", 40, nil) }
                .safeAreaInset(edge: .trailing, spacing: 0) { Mark("right", 30, 90) }
        case "aligned": Room(name: "aligned").safeAreaInset(edge: .bottom, alignment: .trailing, spacing: 0) { Mark("bar", 90, 50) }
        case "nested":
            Room(name: "nested").safeAreaInset(edge: .bottom, spacing: 0) { Mark("inner", nil, 30) }
                .safeAreaInset(edge: .bottom, spacing: 0) { Mark("outer", nil, 50) }
        case "empty": Room(name: "empty").safeAreaInset(edge: .bottom) { if isOpen { Mark("bar", nil, 50) } }
        case "scroll":
            ScrollView { VStack(spacing: 0) { ForEach(0..<14) { Mark("row \($0)", nil, 90) } } }
                .safeAreaInset(edge: .bottom, spacing: 0) { Mark("bar", nil, 50) }
                .safeAreaInset(edge: .top, spacing: 0) { Mark("head", nil, 40) }
        case "list":
            List { ForEach(0..<30) { Text("line \($0)") } }.safeAreaInset(edge: .bottom) { Mark("bar", nil, 50) }
        case "ignoring":
            Color.yellow.ignoresSafeArea().accessibilityElement().accessibilityLabel("sea").safeAreaInset(edge: .bottom, spacing: 0) { Mark("bar", nil, 50) }
        case "titled":
            NavigationStack {
                ScrollView { VStack(spacing: 0) { ForEach(0..<14) { Mark("row \($0)", nil, 90) } } }
                    .navigationTitle("Titled").navigationBarTitleDisplayMode(.inline)
                    .safeAreaInset(edge: .top, spacing: 0) { Mark("head", nil, 40) }
            }
        case "tabs":
            TabView { Room(name: "one").tabItem { Text("One") }; Room(name: "two").tabItem { Text("Two") } }
                .safeAreaInset(edge: .bottom, spacing: 0) { Mark("bar", nil, 50) }
        case "hidden tabs":
            TabView { Room(name: "one").toolbar(.hidden, for: .tabBar).tabItem { Text("One") } }
                .safeAreaInset(edge: .bottom, spacing: 0) { Mark("bar", nil, 50) }
        case "wide bar": Mark("small", 100, 60).safeAreaInset(edge: .bottom) { Mark("bar", nil, 50) }
        default: Text("Some words").safeAreaInset(edge: .bottom) { Text("Words in the bar") }
        }
    }
}
