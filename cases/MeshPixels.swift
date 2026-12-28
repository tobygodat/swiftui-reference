import SwiftUI

/// Mesh gradients without any text, to read their colors. Each is 180 by 180.
struct MeshPixels: View {
    private let even: [SIMD2<Float>] = [[0, 0], [0.5, 0], [1, 0], [0, 0.5], [0.5, 0.5], [1, 0.5], [0, 1], [0.5, 1], [1, 1]]
    private let bent: [SIMD2<Float>] = [[0, 0], [0.3, 0], [1, 0], [0, 0.6], [0.8, 0.3], [1, 0.4], [0, 1], [0.6, 1], [1, 1]]
    private let colors: [Color] = [.red, .yellow, .green, .blue, .white, .orange, .black, .purple, .cyan]
    private let square: [SIMD2<Float>] = [[0, 0], [1, 0], [0, 1], [1, 1]]

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                MeshGradient(width: 2, height: 2, points: square, colors: [.red, .blue, .green, .white]).frame(width: 180, height: 180)
                MeshGradient(width: 2, height: 2, points: square, colors: [.red, .blue, .green, .white], smoothsColors: false).frame(width: 180, height: 180)
            }
            HStack(spacing: 10) {
                MeshGradient(width: 3, height: 3, points: even, colors: colors).frame(width: 180, height: 180)
                MeshGradient(width: 3, height: 3, points: even, colors: colors, smoothsColors: false).frame(width: 180, height: 180)
            }
            HStack(spacing: 10) {
                MeshGradient(width: 3, height: 3, points: bent, colors: colors).frame(width: 180, height: 180)
                MeshGradient(width: 3, height: 3, points: [[0.2, 0.2], [0.5, 0], [1, 0], [0, 0.5], [0.5, 0.5], [1, 0.5], [0, 1], [0.5, 1], [0.8, 0.8]],
                             colors: colors, background: .gray).frame(width: 180, height: 180)
            }
        }
    }
}
