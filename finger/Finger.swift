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
                case "pull": place.press(forDuration: numbers.count > 5 ? numbers[5] : 0, thenDragTo: place.withOffset(CGVector(dx: numbers[2], dy: numbers[3])), withVelocity: XCUIGestureVelocity(numbers[4]), thenHoldForDuration: 0.5)
                case "pinch": try pinch(around: CGPoint(x: numbers[0], y: numbers[1]), to: numbers[2], turning: numbers[3])
                default: break
                }
                try FileManager.default.removeItem(at: touch)
            }
            Thread.sleep(forTimeInterval: 0.05)
        }
    }

    /// Puts two fingers 100 points apart beside each other, and moves them evenly for a second.
    @MainActor func pinch(around middle: CGPoint, to scale: Double, turning degrees: Double) throws {
        let event = XCSynthesizedEventRecord(name: "pinch")
        for side in [-50.0, 50.0] {
            let path = XCPointerEventPath(forTouchAt: CGPoint(x: middle.x + side, y: middle.y), offset: 0)
            for jump in 1...10 {
                let part = Double(jump) / 10, angle = degrees * part * .pi / 180, distance = side * (1 + (scale - 1) * part)
                path.move(to: CGPoint(x: middle.x + distance * cos(angle), y: middle.y + distance * sin(angle)), atOffset: part)
            }
            path.liftUp(atOffset: 1.1)
            event.add(path)
        }
        try event.synthesize()
    }
}
