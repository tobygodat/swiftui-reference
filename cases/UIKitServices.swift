import SwiftUI
import UIKit

struct UIKitServices: View {
    @State private var opened = "not opened"

    var body: some View {
        VStack {
            Button("Copy") {
                let board = UIPasteboard.general
                board.string = "hello"
                print("copied", board.string ?? "nil", board.hasStrings, board.hasURLs, board.strings ?? [], board.url as Any)
                board.url = URL(string: "https://example.com/a")
                print("copied url", board.string ?? "nil", board.hasStrings, board.hasURLs, board.url as Any)
                board.string = nil
                print("cleared", board.string ?? "nil", board.hasStrings)
            }
            Button("Device") {
                let device = UIDevice.current, screen = UIScreen.main
                print(device.name, device.model, device.localizedModel, device.systemName, device.systemVersion, device.userInterfaceIdiom == .phone)
                print(device.isBatteryMonitoringEnabled, device.batteryLevel, device.batteryState.rawValue, device.orientation.rawValue)
                print(screen.bounds, screen.nativeBounds, screen.scale, screen.nativeScale, screen.traitCollection.userInterfaceStyle == .light)
            }
            Button("App") {
                let app = UIApplication.shared
                print(app.applicationState == .active, app.isIdleTimerDisabled, app.applicationIconBadgeNumber, app.supportsAlternateIcons, app.alternateIconName as Any)
                print("scenes", app.connectedScenes.count, app.connectedScenes.first?.activationState == .foregroundActive, app.windows.count)
                let scene = app.connectedScenes.first as? UIWindowScene
                print("window", scene?.windows.first?.bounds as Any, scene?.windows.first?.isKeyWindow as Any, scene?.windows.first?.safeAreaInsets as Any)
                print("root", scene?.windows.first?.rootViewController != nil, scene?.windows.first?.rootViewController?.presentedViewController == nil)
                print("settings", UIApplication.openSettingsURLString)
            }
            Button("Can open") {
                for text in ["https://example.com", "mailto:a@example.com", "no-such-scheme://x", UIApplication.openSettingsURLString] {
                    print(text, UIApplication.shared.canOpenURL(URL(string: text)!))
                }
            }
            Button("Open unknown") {
                UIApplication.shared.open(URL(string: "no-such-scheme://x")!) { ok in opened = "opened \(ok)" }
                print("after open")
            }
            Text(opened)
        }
    }
}
