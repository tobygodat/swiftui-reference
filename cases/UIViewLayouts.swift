import SwiftUI
import UIKit

func named(_ view: UIView, _ name: String) -> UIView {
    view.isAccessibilityElement = true
    view.accessibilityLabel = name
    return view
}

func label(_ text: String, lines: Int = 1) -> UILabel {
    let label = UILabel()
    label.text = text
    label.numberOfLines = lines
    return label
}

struct Pinned: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let box = UIView(), text = label("Pinned"), dot = named(UIView(), "dot"), middle = named(UIView(), "middle")
        for view in [text, dot, middle] { view.translatesAutoresizingMaskIntoConstraints = false; box.addSubview(view) }
        NSLayoutConstraint.activate([
            text.topAnchor.constraint(equalTo: box.topAnchor, constant: 10),
            text.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 20),
            dot.leadingAnchor.constraint(equalTo: text.trailingAnchor, constant: 8),
            dot.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -8),
            dot.centerYAnchor.constraint(equalTo: text.centerYAnchor),
            dot.heightAnchor.constraint(equalToConstant: 12),
            middle.centerXAnchor.constraint(equalTo: box.centerXAnchor),
            middle.bottomAnchor.constraint(equalTo: box.bottomAnchor),
            middle.widthAnchor.constraint(equalTo: box.widthAnchor, multiplier: 0.5),
            middle.heightAnchor.constraint(equalTo: middle.widthAnchor, multiplier: 0.25),
        ])
        return box
    }
    func updateUIView(_ view: UIView, context: Context) {}
}

struct Filled: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let box = UIView(frame: .zero), inside = named(UIView(), "inside")
        inside.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(inside)
        NSLayoutConstraint.activate([
            inside.heightAnchor.constraint(equalTo: box.heightAnchor), inside.widthAnchor.constraint(equalTo: box.widthAnchor),
        ])
        return box
    }
    func updateUIView(_ view: UIView, context: Context) {}
}

struct Sized: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let box = UIView(), text = label("Decides the size")
        text.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(text)
        NSLayoutConstraint.activate([
            text.topAnchor.constraint(equalTo: box.topAnchor, constant: 5), text.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -5),
            text.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 7), text.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -7),
        ])
        return named(box, "sized")
    }
    func updateUIView(_ view: UIView, context: Context) {}
}

struct Stacked: UIViewRepresentable {
    let axis: NSLayoutConstraint.Axis
    func makeUIView(context: Context) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: [label("First"), label("Second one"), label("3")])
        stack.axis = axis
        stack.spacing = 6
        stack.alignment = axis == .vertical ? .leading : .center
        stack.distribution = axis == .vertical ? .fill : .fillEqually
        return stack
    }
    func updateUIView(_ view: UIStackView, context: Context) {}
}

final class Manual: UIView {
    let inner = named(UIView(), "inner")
    init() { super.init(frame: .zero); addSubview(inner); addSubview(stretch) }
    let stretch: UIView = {
        let view = named(UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10)), "stretch")
        view.autoresizingMask = [.flexibleWidth, .flexibleTopMargin]
        return view
    }()
    required init?(coder: NSCoder) { fatalError() }
    override var intrinsicContentSize: CGSize { CGSize(width: 120, height: 44) }
    override func layoutSubviews() {
        super.layoutSubviews()
        print("layout \(bounds.width) \(bounds.height)")
        inner.frame = bounds.insetBy(dx: 5, dy: 5)
    }
}

struct Custom: UIViewRepresentable {
    let fits: Bool
    func makeUIView(context: Context) -> Manual { Manual() }
    func updateUIView(_ view: Manual, context: Context) {}
    func sizeThatFits(_ proposal: ProposedViewSize, uiView: Manual, context: Context) -> CGSize? { fits ? CGSize(width: 90, height: 33) : nil }
}

struct UIViewLayouts: View {
    @State private var page = 0
    var body: some View {
        VStack(spacing: 10) {
            Button("Next") { page += 1 }
            if page == 0 {
                Pinned().frame(width: 300, height: 100)
                Filled().frame(width: 200, height: 50)
                Sized().fixedSize()
                Custom(fits: false).fixedSize()
                Custom(fits: true)
            } else {
                Stacked(axis: .vertical).fixedSize()
                Stacked(axis: .horizontal).frame(width: 300, height: 40)
            }
        }
    }
}
