import SwiftUI

struct Pushed: View {
    let name: String
    var hidden = false
    @State private var count = 0
    var body: some View {
        VStack {
            Text("\(name) count \(count)")
            Button("Add") { count += 1 }
            NavigationLink("Open hidden") { Pushed(name: "Hidden", hidden: true) }
            HStack { Color.gray.frame(width: 6, height: 40).accessibilityElement().accessibilityLabel("edge"); Spacer() }
        }
        .navigationTitle(name)
        .navigationBarBackButtonHidden(hidden)
        .onAppear { print("appear \(name)") }
        .onDisappear { print("disappear \(name)") }
    }
}

/// Swiping back from the left edge with a finger: a short swipe that is given up, a long one, and one without a back button.
struct NavSwipeBack: View {
    var body: some View {
        NavigationStack {
            NavigationLink("Open") { Pushed(name: "Page") }
                .navigationTitle("Home")
                .onAppear { print("appear Home") }
                .onDisappear { print("disappear Home") }
        }
    }
}
