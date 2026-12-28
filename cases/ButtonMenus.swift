import SwiftUI
import UIKit

private struct Menus: UIViewRepresentable {
    @MainActor final class Coordinator: NSObject, UIContextMenuInteractionDelegate {
        func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
            print("asks at", Int(location.x.rounded()), Int(location.y.rounded()))
            return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { suggested in
                print("suggested", suggested.count)
                return UIMenu(title: "Heading", children: [UIAction(title: "Copy") { _ in print("copy") }, UIAction(title: "Erase", attributes: .destructive) { _ in print("erase") }])
            }
        }
        func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willDisplayMenuFor configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) { print("will display") }
        func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willEndFor configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) { print("will end") }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIStackView {
        let menu = UIMenu(children: [UIAction(title: "First") { _ in print("first") }, UIAction(title: "Second", state: .on) { _ in print("second") }])
        let direct = UIButton(type: .system), held = UIButton(type: .system), box = UILabel()
        direct.setTitle("Direct", for: .normal)
        direct.menu = menu
        direct.showsMenuAsPrimaryAction = true
        held.setTitle("Held", for: .normal)
        held.menu = menu
        for button in [direct, held] {
            button.addAction(UIAction { _ in print("touched") }, for: .touchUpInside)
            button.addAction(UIAction { _ in print("menu triggered") }, for: .menuActionTriggered)
        }
        box.text = "Box"
        box.isUserInteractionEnabled = true
        box.addInteraction(UIContextMenuInteraction(delegate: context.coordinator))
        let stack = UIStackView(arrangedSubviews: [direct, held, box])
        stack.axis = .vertical
        stack.spacing = 40
        stack.distribution = .fillEqually
        return stack
    }

    func updateUIView(_ view: UIStackView, context: Context) {}
}

/// UIKit's menus on a button and on another view, opened by a touch and by a hold. Needs real touches.
struct ButtonMenus: View {
    var body: some View { VStack { Menus().frame(width: 200, height: 200); Spacer() }.padding(.top, 100) }
}
