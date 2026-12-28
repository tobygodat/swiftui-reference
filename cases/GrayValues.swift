import UIKit

/// The gray that getWhite gives for colors that are not gray, and for some that are.
@main struct GrayValues {
    @MainActor static func main() {
        func show(_ name: String, _ color: UIColor) {
            var white: CGFloat = -1, alpha: CGFloat = -1
            let known = color.getWhite(&white, alpha: &alpha)
            print(name, known, String(format: "%.6f %.6f", white, alpha))
        }
        let steps: [CGFloat] = [0, 0.05, 0.2, 0.5, 0.8, 1]
        for step in steps {
            show("red \(step)", UIColor(red: step, green: 0, blue: 0, alpha: 1))
            show("green \(step)", UIColor(red: 0, green: step, blue: 0, alpha: 1))
            show("blue \(step)", UIColor(red: 0, green: 0, blue: step, alpha: 1))
            show("gray \(step)", UIColor(red: step, green: step, blue: step, alpha: 1))
            show("white \(step)", UIColor(white: step, alpha: 1))
        }
        for red in steps where red != 0.05 {
            for green in steps where green != 0.05 {
                for blue in steps where blue != 0.05 { show("\(red) \(green) \(blue)", UIColor(red: red, green: green, blue: blue, alpha: 0.4)) }
            }
        }
        show("wide", UIColor(red: 1.2, green: -0.2, blue: 0.1, alpha: 1))
        show("display P3", UIColor(displayP3Red: 1, green: 0, blue: 0, alpha: 1))
        show("system red", .systemRed.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light)))
        show("hue", UIColor(hue: 0.6, saturation: 0.7, brightness: 0.8, alpha: 0.5))
        print("no pointers", UIColor.red.getWhite(nil, alpha: nil))
    }
}
