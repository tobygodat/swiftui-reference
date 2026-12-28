import SwiftUI
import UIKit

struct Wrap: UIViewRepresentable {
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

func picture() -> UIImage {
    UIGraphicsImageRenderer(size: CGSize(width: 60, height: 40)).image { context in
        UIColor.red.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 60, height: 40))
    }
}

struct UIViewSizes: View {
    @State private var page = 0

    var body: some View {
        VStack {
            Button("Next") { page += 1 }
            Text("Page \(page)")
            if page == 0 {
                Wrap(name: "text view") { let v = UITextView(); v.text = "Some words"; v.font = .preferredFont(forTextStyle: .body); return v }.frame(height: 80)
                Wrap(name: "still text view") { let v = UITextView(); v.text = "Some words"; v.isScrollEnabled = false; v.font = .systemFont(ofSize: 17); return v }
                Wrap(name: "fixed field") { let v = UITextField(); v.text = "abc"; return v }.fixedSize()
                Wrap(name: "rounded field") { let v = UITextField(); v.text = "abc"; v.borderStyle = .roundedRect; return v }.fixedSize()
                Wrap(name: "medium spinner") { let v = UIActivityIndicatorView(style: .medium); v.startAnimating(); return v }
                Wrap(name: "stopped spinner") { UIActivityIndicatorView(style: .medium) }
                Wrap(name: "switch") { UISwitch() }
                Wrap(name: "slider") { UISlider() }
                Wrap(name: "progress") { let v = UIProgressView(progressViewStyle: .default); v.progress = 0.5; return v }
            } else if page == 1 {
                Wrap(name: "image") { UIImageView(image: picture()) }
                Wrap(name: "fixed image") { UIImageView(image: picture()) }.fixedSize()
                Wrap(name: "hugging image") { let v = UIImageView(image: picture()); v.setContentHuggingPriority(.required, for: .vertical); return v }
                Wrap(name: "search bar") { let v = UISearchBar(); v.placeholder = "Search"; return v }
                Wrap(name: "button") { let v = UIButton(type: .system); v.setTitle("Press", for: .normal); return v }.fixedSize()
                Wrap(name: "segments") { UISegmentedControl(items: ["One", "Two"]) }
                Wrap(name: "stepper") { UIStepper() }
                Wrap(name: "dots") { let v = UIPageControl(); v.numberOfPages = 3; return v }.fixedSize()
            } else {
                Wrap(name: "label") { let v = UILabel(); v.text = "Fills the height"; return v }
                Wrap(name: "wide label") { let v = UILabel(); v.text = "Words that go on for longer than the phone is wide so they do not fit"; v.numberOfLines = 0; return v }.fixedSize(horizontal: false, vertical: true)
                Wrap(name: "low label") {
                    let v = UILabel(); v.text = "Words that go on for longer than the phone is wide so they do not fit"
                    v.setContentCompressionResistancePriority(.defaultLow, for: .horizontal); return v
                }.frame(width: 200)
                Wrap(name: "framed view") { UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 30)) }.fixedSize()
                Wrap(name: "blur") { UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial)) }.frame(height: 20)
                Wrap(name: "scroll view") { UIScrollView() }.frame(height: 20)
            }
        }
    }
}
