import SwiftUI
import UIKit

private final class Page: UIViewController {
    let name: String
    init(name: String) { self.name = name; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemYellow
        let close = UIButton(type: .system, primaryAction: UIAction(title: "Leave \(name)") { [weak self] _ in
            if let stack = self?.navigationController { stack.popViewController(animated: true) } else { self?.dismiss(animated: true) { print("dismissed") } }
        })
        close.frame = CGRect(x: 100, y: 200, width: 200, height: 40)
        view.addSubview(close)
    }

    func show(_ moment: String) {
        print(name, moment, "presented", isBeingPresented, "dismissed", isBeingDismissed, "in", isMovingToParent, "out", isMovingFromParent, "coordinator", transitionCoordinator != nil)
    }

    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); show("will appear") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); show("did appear") }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); show("did disappear") }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        show("will disappear")
        transitionCoordinator?.animate(alongsideTransition: nil) { [name] in print(name, "transition ends, cancelled", $0.isCancelled) }
    }
}

/// What a view controller knows about its own coming and going, presented and pushed.
struct DismissStates: View {
    func top() -> UIViewController { (UIApplication.shared.connectedScenes.first as! UIWindowScene).keyWindow!.rootViewController! }

    var body: some View {
        VStack {
            Button("Present") { top().present(Page(name: "sheet"), animated: true) { print("presented") } }
            Button("Cover") { let page = Page(name: "cover"); page.modalPresentationStyle = .fullScreen; top().present(page, animated: true) }
            Button("Push") {
                let stack = UINavigationController(rootViewController: Page(name: "root"))
                stack.modalPresentationStyle = .fullScreen
                top().present(stack, animated: false) { stack.pushViewController(Page(name: "pushed"), animated: true) }
            }
        }
    }
}
