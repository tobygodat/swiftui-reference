import SwiftUI
import UIKit

final class Page: UIHostingController<PageText> {
    let name: String
    init(_ name: String) { self.name = name; super.init(rootView: PageText(name: name)) }
    required init?(coder: NSCoder) { nil }
    override func viewDidLoad() { super.viewDidLoad(); print("\(name) loaded") }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); print("\(name) will appear \(animated)") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); print("\(name) did appear \(animated)") }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); print("\(name) will disappear \(animated)") }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); print("\(name) did disappear \(animated)") }
}

struct PageText: View {
    let name: String
    var body: some View {
        Text("Page \(name)").frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.yellow.accessibilityElement().accessibilityLabel("page \(name)"))
            .onAppear { print("\(name) onAppear") }.onDisappear { print("\(name) onDisappear") }
    }
}

struct Pager: UIViewControllerRepresentable {
    let pages: [Page]
    let dots: Bool
    @Binding var shown: Int
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIViewController(context: Context) -> UIPageViewController {
        let pager = UIPageViewController(transitionStyle: .scroll, navigationOrientation: .horizontal)
        pager.dataSource = dots ? context.coordinator.dotted : context.coordinator
        pager.delegate = context.coordinator
        return pager
    }
    func updateUIViewController(_ pager: UIPageViewController, context: Context) {
        context.coordinator.parent = self
        guard pager.viewControllers?.first !== pages[shown] else { return }
        pager.setViewControllers([pages[shown]], direction: .forward, animated: false) { print("set \($0)") }
    }
    class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        var parent: Pager
        lazy var dotted = Dotted(self)
        init(_ parent: Pager) { self.parent = parent }
        func pageViewController(_ pager: UIPageViewController, viewControllerBefore controller: UIViewController) -> UIViewController? {
            let page = controller as! Page, index = parent.pages.firstIndex(of: page)!
            print("~before \(page.name)")
            return index == 0 ? nil : parent.pages[index - 1]
        }
        func pageViewController(_ pager: UIPageViewController, viewControllerAfter controller: UIViewController) -> UIViewController? {
            let page = controller as! Page, index = parent.pages.firstIndex(of: page)!
            print("~after \(page.name)")
            return index + 1 == parent.pages.count ? nil : parent.pages[index + 1]
        }
        func pageViewController(_ pager: UIPageViewController, willTransitionTo pending: [UIViewController]) {
            print("will turn to \(pending.map { ($0 as! Page).name })")
        }
        func pageViewController(_ pager: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
            print("turned \(finished) from \(previousViewControllers.map { ($0 as! Page).name }) \(completed)")
            if completed { parent.shown = parent.pages.firstIndex(of: pager.viewControllers!.first as! Page)! }
        }
    }
    final class Dotted: NSObject, UIPageViewControllerDataSource {
        unowned let base: Coordinator
        init(_ base: Coordinator) { self.base = base }
        func pageViewController(_ pager: UIPageViewController, viewControllerBefore controller: UIViewController) -> UIViewController? { base.pageViewController(pager, viewControllerBefore: controller) }
        func pageViewController(_ pager: UIPageViewController, viewControllerAfter controller: UIViewController) -> UIViewController? { base.pageViewController(pager, viewControllerAfter: controller) }
        func presentationCount(for pager: UIPageViewController) -> Int { base.parent.pages.count }
        func presentationIndex(for pager: UIPageViewController) -> Int { base.parent.shown }
    }
}

struct PageControllers: View {
    @State private var shown = 0
    @State private var dots = false
    @State private var pages = ["one", "two", "three"].map(Page.init)
    var body: some View {
        VStack {
            Text("Shown \(shown)")
            Button("First") { shown = 0 }
            Button("Dots") { dots = true; shown = 0; pages = ["a", "b"].map(Page.init) }
            Pager(pages: pages, dots: dots, shown: $shown).id(dots).frame(height: 300)
        }
    }
}
