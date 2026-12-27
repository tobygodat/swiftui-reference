import SwiftUI

/// Gradients, outlines, shadows and see-through colors on labelled shapes.
struct PaintCards: View {
    private let warm = [Color(red: 1, green: 0.6, blue: 0.2), Color(red: 0.8, green: 0.1, blue: 0.3)]

    private func named(_ name: String, _ content: some View) -> some View {
        content.accessibilityElement().accessibilityLabel(name)
    }

    var body: some View {
        VStack(spacing: 28) {
            HStack(spacing: 28) {
                named("linear", RoundedRectangle(cornerRadius: 20).fill(LinearGradient(colors: warm, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 150, height: 100))
                named("radial", Circle().fill(RadialGradient(colors: warm, center: .center, startRadius: 5, endRadius: 50)).frame(width: 100, height: 100))
            }
            HStack(spacing: 28) {
                named("angular", Circle().fill(AngularGradient(colors: [.red, .yellow, .green, .blue, .red], center: .center)).frame(width: 100, height: 100))
                named("blue gradient", RoundedRectangle(cornerRadius: 20).fill(Color.blue.gradient).frame(width: 150, height: 100))
            }
            HStack(spacing: 28) {
                named("soft shadow", RoundedRectangle(cornerRadius: 16).fill(.white).frame(width: 120, height: 80).shadow(radius: 10))
                named("moved shadow", RoundedRectangle(cornerRadius: 16).fill(.orange).frame(width: 120, height: 80)
                    .shadow(color: .black.opacity(0.4), radius: 6, x: 4, y: 8))
            }
            HStack(spacing: 28) {
                named("outline", Capsule().strokeBorder(.purple, lineWidth: 3).frame(width: 120, height: 50))
                named("dashes", RoundedRectangle(cornerRadius: 12).stroke(.green, style: StrokeStyle(lineWidth: 2, dash: [8, 4])).frame(width: 120, height: 50))
            }
            HStack(spacing: 0) {
                named("red half", Color.red.opacity(0.5).frame(width: 60, height: 60))
                named("gray", Color.gray.frame(width: 60, height: 60))
                named("mint", Color.mint.frame(width: 60, height: 60))
                named("turned", Rectangle().fill(.indigo).frame(width: 40, height: 40).rotationEffect(.degrees(45)).frame(width: 60, height: 60))
            }
        }
    }
}
