import SwiftUI
import UIKit

struct Paint: UIViewRepresentable {
    let name: String
    let make: () -> UIView
    func makeUIView(context: Context) -> UIView {
        let view = make()
        view.isAccessibilityElement = true
        view.accessibilityLabel = name
        return view
    }
    func updateUIView(_ view: UIView, context: Context) {}
}

final class Drawn: UIView {
    override class var layerClass: AnyClass { CAShapeLayer.self }
    init() {
        super.init(frame: .zero)
        let shape = layer as! CAShapeLayer
        shape.path = UIBezierPath(rect: CGRect(x: 10, y: 10, width: 20, height: 20)).cgPath
        shape.fillColor = UIColor.systemGreen.cgColor
    }
    required init?(coder: NSCoder) { fatalError() }
}

struct UIViewPixels: View {
    @State private var page = 0
    var body: some View {
        VStack {
            Button("Next") { page += 1 }
            Group {
                if page == 0 {
                    Paint(name: "plain") { let v = UIView(); v.backgroundColor = .systemRed; return v }
                    Paint(name: "round") { let v = UIView(); v.backgroundColor = .systemBlue; v.layer.cornerRadius = 20; return v }
                    Paint(name: "bordered") { let v = UIView(); v.layer.borderWidth = 6; v.layer.borderColor = UIColor.purple.cgColor; return v }
                    Paint(name: "faint") { let v = UIView(); v.backgroundColor = .black; v.alpha = 0.5; return v }
                    Paint(name: "gradient") {
                        let v = UIView(), g = CAGradientLayer()
                        g.colors = [UIColor.red.cgColor, UIColor.blue.cgColor]
                        g.frame = CGRect(x: 0, y: 0, width: 200, height: 40)
                        v.layer.addSublayer(g)
                        return v
                    }
                    Paint(name: "shape") { Drawn() }
                    Paint(name: "text view") { let v = UITextView(); v.text = "Words"; v.textColor = .systemOrange; return v }
                    Paint(name: "label") { let v = UILabel(); v.text = "Words"; v.textAlignment = .right; v.backgroundColor = .yellow; return v }
                } else {
                    Paint(name: "switch off") { UISwitch() }
                    Paint(name: "switch on") { let v = UISwitch(); v.isOn = true; return v }
                    Paint(name: "slider") { let v = UISlider(); v.value = 0.5; return v }
                    Paint(name: "progress") { let v = UIProgressView(progressViewStyle: .default); v.progress = 0.5; return v }
                    Paint(name: "search bar") { let v = UISearchBar(); v.placeholder = "Search"; return v }
                    Paint(name: "search minimal") { let v = UISearchBar(); v.searchBarStyle = .minimal; return v }
                    Paint(name: "clipped") {
                        let v = UIView(), big = UIView(frame: CGRect(x: 100, y: -20, width: 200, height: 200))
                        big.backgroundColor = .green; v.addSubview(big); v.clipsToBounds = true; return v
                    }
                    Paint(name: "disabled field") { let v = UITextField(); v.placeholder = "disabled field"; v.text = "MMMM"; v.isEnabled = false; return v }
                }
            }.frame(width: 200, height: 40)
        }
    }
}
