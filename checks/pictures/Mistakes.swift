import SwiftUI

/// The same screen right, with four mistakes, and right again. The picture scores must notice each mistake.
struct Mistakes: View {
    @State private var step = 0
    var body: some View {
        VStack(spacing: 30) {
            Button("Next") { step += 1 }
            Text("A line of plain text").fontWeight(step == 2 ? .semibold : .regular)
            RoundedRectangle(cornerRadius: 16)
                .fill(step == 1 ? Color(red: 0.25, green: 0.5, blue: 0.8) : Color(red: 0.2, green: 0.5, blue: 0.9))
                .frame(width: 200, height: 120)
                .shadow(color: .black.opacity(step == 3 ? 0 : 0.3), radius: 8, y: 4)
                .accessibilityElement().accessibilityLabel("card")
            Rectangle().fill(.green).frame(width: 60, height: 60)
                .accessibilityElement().accessibilityLabel("square")
                .offset(x: step == 4 ? 2 : 0)
        }
    }
}
