import SwiftUI
import UIKit

/// The sizes UIKit computes for views with constraints and for hosted SwiftUI views.
struct FittingSizes: View {
    func show(_ name: String, _ view: UIView) {
        let small = view.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize), large = view.systemLayoutSizeFitting(UIView.layoutFittingExpandedSize)
        let wide = view.systemLayoutSizeFitting(CGSize(width: 200, height: 0), withHorizontalFittingPriority: .required, verticalFittingPriority: .fittingSizeLevel)
        let own = view.intrinsicContentSize
        print(name, "compressed", small.width, small.height, "expanded", large.width, large.height, "200 wide", wide.width, wide.height, "own", own.width, own.height)
    }

    func filled(_ child: UIView, inset: CGFloat) -> UIView {
        let view = UIView()
        child.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(child)
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: view.topAnchor, constant: inset), child.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -inset),
            child.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: inset), child.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -inset),
        ])
        return view
    }

    var body: some View {
        Text("Sizes").onAppear {
            print("constants", UIView.layoutFittingCompressedSize, UIView.layoutFittingExpandedSize)
            let label = UILabel()
            label.text = "Several words that need more than one line"
            label.numberOfLines = 0
            show("label", label)
            show("label in 10", filled(label, inset: 10))
            show("empty", UIView())
            let narrow = UILabel()
            narrow.text = label.text
            narrow.numberOfLines = 0
            narrow.widthAnchor.constraint(equalToConstant: 120).isActive = true
            show("120 wide", narrow)
            show("120 wide in 10", filled(narrow, inset: 10))
            let stack = UIStackView(arrangedSubviews: [UISwitch(), UIActivityIndicatorView(style: .medium)])
            stack.spacing = 8
            show("stack", stack)
            let hosted = UIHostingController(rootView: Text("Hosted").padding(10))
            show("hosted", hosted.view)
            print("hosted fits", hosted.sizeThatFits(in: CGSize(width: 200, height: 1000)))
            show("hosted fills", UIHostingController(rootView: Color.red).view)
            show("hosted long", UIHostingController(rootView: Text("Several words that need more than one line")).view)
        }
    }
}
