import SwiftUI
import UIKit

struct Start: View {
    @Environment(\.scenePhase) private var phase
    @State private var count = 0
    var body: some View {
        VStack {
            Text("Count \(count)").onAppear { print("onAppear") }
            Button("Add") { count += 1 }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in print("view heard didBecomeActive") }
    }
}

@main final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        print("didFinishLaunching", application.delegate === self, application === UIApplication.shared)
        return true
    }
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        print("configurationForConnecting", session.role == .windowApplication)
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
    func applicationDidBecomeActive(_ application: UIApplication) { print("applicationDidBecomeActive") }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        print("willConnectTo")
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: Start())
        self.window = window
        window.makeKeyAndVisible()
        print("visible", window.isKeyWindow, window.frame)
    }
    func sceneWillEnterForeground(_ scene: UIScene) { print("sceneWillEnterForeground") }
    func sceneDidBecomeActive(_ scene: UIScene) { print("sceneDidBecomeActive") }
}
