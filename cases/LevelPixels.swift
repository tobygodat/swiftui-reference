import SwiftUI

/// How strong the levels of a color are, and of the style in use.
struct LevelPixels: View {
    @State private var page = 0
    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1 }
            switch page {
            case 0:
                Rectangle().fill(.red).frame(height: 60).accessibilityElement().accessibilityLabel("Red")
                Rectangle().fill(.red.secondary).frame(height: 60).accessibilityElement().accessibilityLabel("Second")
                Rectangle().fill(.red.tertiary).frame(height: 60).accessibilityElement().accessibilityLabel("Third")
                Rectangle().fill(.red.quaternary).frame(height: 60).accessibilityElement().accessibilityLabel("Fourth")
                Rectangle().fill(.red.quinary).frame(height: 60).accessibilityElement().accessibilityLabel("Fifth")
            default:
                VStack(spacing: 0) {
                    Rectangle().fill(.white.secondary).frame(height: 60).accessibilityElement().accessibilityLabel("White second")
                    Rectangle().fill(.white.tertiary).frame(height: 60).accessibilityElement().accessibilityLabel("White third")
                }.background(.black)
                Text("Shadow").padding().background(.shadow(.drop(color: .black, radius: 4, y: -2)))
            }
            Spacer()
        }
    }
}
