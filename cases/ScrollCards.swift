import SwiftUI

/// Cards in a row that scrolls sideways: how wide a strip with a spacer and a long name get in each.
struct ScrollCards: View {
    private func strip(_ name: String) -> some View {
        HStack {
            Text("\(name) 4")
            Spacer()
            Text("\(name) 30 min")
        }
        .background(Color.yellow)
    }

    private func card(_ name: String) -> some View {
        VStack(alignment: .leading) {
            ZStack(alignment: .bottom) {
                Color.blue.frame(width: 155, height: 100).accessibilityElement().accessibilityLabel("\(name) picture")
                strip(name)
            }
            Text("\(name) has a name that is much longer than its picture").font(.caption)
        }
        .padding(.leading, 15)
    }

    var body: some View {
        VStack(spacing: 20) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 0) { ForEach(["A", "B", "C"], id: \.self) { card($0) } }
            }
            .frame(height: 140)
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 0) { ForEach(["D", "E"], id: \.self) { card($0) } }
            }
            .frame(height: 140)
            card("F").fixedSize()
            strip("G").fixedSize()
        }
    }
}
