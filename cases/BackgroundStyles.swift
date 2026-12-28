import SwiftUI

private let red = Color(red: 1, green: 0, blue: 0), blue = Color(red: 0, green: 0, blue: 1), green = Color(red: 0, green: 1, blue: 0)

/// What `backgroundStyle` colors. Each row is 60 points high and full width, the first from the top of the safe area at 62.
struct BackgroundStyles: View {
    var body: some View {
        VStack(spacing: 0) {
            Color.clear.background().backgroundStyle(red).frame(height: 60)
            Color.clear.background(.background).backgroundStyle(red).frame(height: 60)
            Color.clear.background(in: Rectangle()).backgroundStyle(red).frame(height: 60)
            Color.clear.backgroundStyle(red).background().frame(height: 60)
            Color.clear.background().backgroundStyle(red).backgroundStyle(blue).frame(height: 60)
            Rectangle().fill(.background).backgroundStyle(green).frame(height: 60)
            Rectangle().fill(.background.opacity(0.5)).backgroundStyle(red).frame(height: 60)
            GroupBox { Color.clear }.backgroundStyle(red).frame(height: 60)
            Rectangle().fill(.background.secondary).backgroundStyle(red).frame(height: 60)
            Color.clear.background(.background.shadow(.drop(radius: 1))).backgroundStyle(LinearGradient(colors: [red, blue], startPoint: .leading, endPoint: .trailing)).frame(height: 60)
            Color.clear.background(BackgroundStyle()).backgroundStyle(.tint).tint(green).frame(height: 60)
            Spacer(minLength: 0)
        }
        .foregroundStyle(.black)
    }
}
