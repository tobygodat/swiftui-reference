import SwiftUI

/// The colors of gradients and shapes written as styles, read at points inside and beside them. Each sample is 100 x 100.
struct FormPixels: View {
    @State private var page = 0
    @State private var dark = false
    private let two: [Color] = [.red, .blue]
    private let style = AnyShapeStyle(.linearGradient(colors: [.red, .blue], startPoint: .leading, endPoint: .trailing))

    private func sample(_ name: String, @ViewBuilder _ view: () -> some View) -> some View {
        view().frame(width: 100, height: 100).accessibilityElement().accessibilityLabel(name)
    }

    var body: some View {
        VStack(spacing: 20) {
            HStack { Button("Next") { page += 1 }; Button("Dark") { dark.toggle() } }
            if page == 0 {
                HStack(spacing: 20) {
                    sample("linear") { Rectangle().foregroundStyle(.linearGradient(colors: two, startPoint: .bottomLeading, endPoint: .topTrailing)) }
                    sample("angular") { Rectangle().foregroundStyle(.angularGradient(colors: two, center: .center, startAngle: Angle(degrees: 0), endAngle: Angle(degrees: 180))) }
                    sample("radial") { Rectangle().fill(RadialGradient(colors: [.red, .clear], center: .top, startRadius: 10, endRadius: 80)) }
                }
                HStack(spacing: 20) {
                    sample("any") { Rectangle().fill(style) }
                    sample("border") { Color.clear.border(.quaternary, width: 20) }
                    sample("elliptical") { Rectangle().fill(.ellipticalGradient(colors: two)) }
                }
            } else {
                HStack(spacing: 20) {
                    sample("continuous") { RoundedRectangle(cornerRadius: 40, style: .continuous).fill(.black) }
                    sample("circular") { RoundedRectangle(cornerRadius: 40, style: .circular).fill(.black) }
                    sample("uneven") { UnevenRoundedRectangle(topLeadingRadius: 50, bottomTrailingRadius: 20, style: .circular).fill(.black) }
                }
                HStack(spacing: 20) {
                    sample("round") { Path { $0.move(to: CGPoint(x: 20, y: 50)); $0.addLine(to: CGPoint(x: 80, y: 50)) }.stroke(.black, style: StrokeStyle(lineWidth: 30, lineCap: .round, lineJoin: .round)) }
                    sample("square") { Path { $0.move(to: CGPoint(x: 20, y: 50)); $0.addLine(to: CGPoint(x: 80, y: 50)) }.stroke(.black, style: StrokeStyle(lineWidth: 30, lineCap: .square)) }
                    sample("dash") { Path { $0.move(to: CGPoint(x: 0, y: 50)); $0.addLine(to: CGPoint(x: 100, y: 50)) }.stroke(.black, style: StrokeStyle(lineWidth: 30, dash: [20, 10], dashPhase: 5)) }
                }
            }
        }
        .preferredColorScheme(dark ? .dark : .light)
    }
}
