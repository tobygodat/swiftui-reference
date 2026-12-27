import UIKit

@main @MainActor enum UIKitNames {
    static func main() {
        let names: [(String, Notification.Name)] = [
            ("didBecomeActive", UIApplication.didBecomeActiveNotification), ("willResignActive", UIApplication.willResignActiveNotification),
            ("didEnterBackground", UIApplication.didEnterBackgroundNotification), ("willEnterForeground", UIApplication.willEnterForegroundNotification),
            ("willTerminate", UIApplication.willTerminateNotification), ("didFinishLaunching", UIApplication.didFinishLaunchingNotification),
            ("memory", UIApplication.didReceiveMemoryWarningNotification), ("screenshot", UIApplication.userDidTakeScreenshotNotification),
            ("time", UIApplication.significantTimeChangeNotification), ("orientation", UIDevice.orientationDidChangeNotification),
            ("batteryLevel", UIDevice.batteryLevelDidChangeNotification), ("batteryState", UIDevice.batteryStateDidChangeNotification),
            ("keyboardWillShow", UIResponder.keyboardWillShowNotification), ("keyboardDidShow", UIResponder.keyboardDidShowNotification),
            ("keyboardWillHide", UIResponder.keyboardWillHideNotification), ("keyboardDidHide", UIResponder.keyboardDidHideNotification),
            ("keyboardWillChangeFrame", UIResponder.keyboardWillChangeFrameNotification), ("pasteboard", UIPasteboard.changedNotification),
            ("sceneActive", UIScene.didActivateNotification), ("sceneBackground", UIScene.didEnterBackgroundNotification),
            ("textDidChange", UITextField.textDidChangeNotification), ("contentSize", UIContentSizeCategory.didChangeNotification),
        ]
        for (name, value) in names { print(name, value.rawValue) }
        print(UIResponder.keyboardFrameEndUserInfoKey, UIResponder.keyboardFrameBeginUserInfoKey, UIResponder.keyboardAnimationDurationUserInfoKey)
        print(UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4), CGRect(x: 0, y: 0, width: 100, height: 50).inset(by: UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)))
        print(UIContentSizeCategory.large.rawValue, UIBackgroundTaskIdentifier.invalid.rawValue, UIImpactFeedbackGenerator.FeedbackStyle.heavy.rawValue)
    }
}
