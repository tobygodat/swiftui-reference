import XCTest

final class Finger: XCTestCase {
    /// Touches the screen as the file `touch` says, then removes that file, until it is killed.
    @MainActor func testTouches() throws {
        let folder = URL(fileURLWithPath: ProcessInfo.processInfo.environment["FINGER"]!)
        let touch = folder.appendingPathComponent("touch")
        let screen = XCUIApplication(bundleIdentifier: "com.apple.springboard").coordinate(withNormalizedOffset: .zero)
        try Data().write(to: folder.appendingPathComponent("ready"))
        while true {
            if let text = try? String(contentsOf: touch, encoding: .utf8) {
                let words = text.split(separator: "|"), numbers = words.dropFirst().compactMap { Double($0) }
                let place = screen.withOffset(CGVector(dx: numbers[0], dy: numbers[1]))
                switch words[0] {
                case "touch": place.tap()
                case "touch twice": place.doubleTap()
                case "press": place.press(forDuration: numbers[2])
                case "drag": place.press(forDuration: numbers.count > 4 ? numbers[4] : 0, thenDragTo: place.withOffset(CGVector(dx: numbers[2], dy: numbers[3])))
                case "pull": place.press(forDuration: 0, thenDragTo: place.withOffset(CGVector(dx: numbers[2], dy: numbers[3])), withVelocity: XCUIGestureVelocity(numbers[4]), thenHoldForDuration: 0.5)
                default: break
                }
                try FileManager.default.removeItem(at: touch)
            }
            Thread.sleep(forTimeInterval: 0.05)
        }
    }
}
