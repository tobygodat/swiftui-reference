import SwiftUI
import UIKit

final class Delegate: NSObject, UIApplicationDelegate, ObservableObject {
    @Published var taps = 0
    override init() { super.init(); print("delegate init") }
    func application(_ application: UIApplication, willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool { print("willFinish"); return true }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool { print("didFinish"); return true }
}

struct Taps: View {
    @EnvironmentObject var delegate: Delegate
    var body: some View {
        VStack {
            Text("Taps \(delegate.taps)").onAppear { print("onAppear") }
            Button("Tap") { delegate.taps += 1 }
            Button("Who") { print("same", UIApplication.shared.delegate === delegate, UIApplication.shared.delegate is Delegate) }
        }
    }
}

@main struct DelegateAdaptor: App {
    @UIApplicationDelegateAdaptor(Delegate.self) var delegate
    init() { print("app init") }
    var body: some Scene { WindowGroup { Taps() } }
}
