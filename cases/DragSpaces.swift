import SwiftUI

/// Where a drag starts and ends in each coordinate space, for a box that stands still and one that has been moved and scaled.
struct DragSpaces: View {
    var body: some View {
        VStack(spacing: 20) {
            box("local", .local)
            box("global", .global)
            box("named", .named("column"))
            box("default", nil)
            box("moved", .local, scale: 0.5).offset(x: 60)
        }
        .padding(.leading, 30).frame(maxWidth: .infinity, alignment: .leading)
        .coordinateSpace(.named("column"))
    }

    private func box(_ name: String, _ space: some CoordinateSpaceProtocol, scale: CGFloat = 1) -> some View {
        look(name).gesture(DragGesture(minimumDistance: 10, coordinateSpace: space).onEnded { said(name, $0) }).scaleEffect(scale)
    }

    private func box(_ name: String, _ space: Never?) -> some View {
        look(name).gesture(DragGesture().onEnded { said(name, $0) })
    }

    private func look(_ name: String) -> some View {
        Color.gray.frame(width: 120, height: 80).accessibilityElement().accessibilityLabel(name)
    }

    private func said(_ name: String, _ value: DragGesture.Value) {
        func whole(_ number: CGFloat) -> Int { Int(number.rounded()) }
        print("\(name) start \(whole(value.startLocation.x)) \(whole(value.startLocation.y)) moved \(whole(value.translation.width)) \(whole(value.translation.height)) end \(whole(value.location.x)) \(whole(value.location.y))")
    }
}
