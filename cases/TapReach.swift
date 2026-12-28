import SwiftUI

/// How far beside a button or a view with a tap gesture a finger still reaches it, on empty ground and on a parent that hears taps itself. Needs real touches.
struct TapReach: View {
    @State private var page = 0

    var body: some View {
        VStack(spacing: 0) {
            Button("Next") { page += 1 }
            Spacer().frame(height: 200)
            switch page {
            case 0: Button("Small") { print("small") }
            case 1: Text("Heard").onTapGesture { print("heard") }
            case 2: Text("Tall").frame(width: 100, height: 80).background(Color.yellow).onTapGesture { print("tall") }
            default:
                VStack(spacing: 100) { Button("Inside") { print("inside") }; Text("Low") }
                    .frame(width: 300).contentShape(Rectangle()).onTapGesture { print("parent") }
            }
            Spacer()
        }
    }
}
