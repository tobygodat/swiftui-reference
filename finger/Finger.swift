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

/// Walks through elements/TeaShop.swift and writes what XCUITest sees on each screen. See elements.py.
final class Elements: XCTestCase {
    @MainActor func testScreens() throws {
        guard let folder = ProcessInfo.processInfo.environment["ELEMENTS"].map(URL.init(fileURLWithPath:)) else { throw XCTSkip("elements.py asks for this") }
        let app = XCUIApplication(bundleIdentifier: "reference.TeaShop")
        var screens: [[String: Any]] = []
        func told(_ element: any XCUIElementSnapshot) -> [String: Any] {
            let frame = element.frame
            var row: [String: Any] = ["type": element.elementType.rawValue, "frame": [frame.minX, frame.minY, frame.width, frame.height].map { (Double($0) * 100).rounded() / 100 }]
            if !element.identifier.isEmpty { row["identifier"] = element.identifier }
            if !element.label.isEmpty { row["label"] = element.label }
            if !element.title.isEmpty { row["title"] = element.title }
            if let value = element.value { row["value"] = "\(value)" }
            if let hint = element.placeholderValue { row["placeholder"] = hint }
            if !element.isEnabled { row["enabled"] = false }
            if element.isSelected { row["selected"] = true }
            if element.hasFocus { row["focus"] = true }
            if !element.children.isEmpty { row["children"] = element.children.map(told) }
            return row
        }
        func save() throws {
            try JSONSerialization.data(withJSONObject: screens, options: [.sortedKeys, .prettyPrinted]).write(to: folder.appendingPathComponent("elements.json"))
        }
        func record(_ name: String, _ facts: @autoclosure () -> [String: Any] = [:]) throws {
            Thread.sleep(forTimeInterval: 1)
            screens.append(["screen": name, "facts": facts(), "tree": told(try app.snapshot())])
            try save()
        }
        /// Goes on after what isn't there, so that one run records everything else.
        func tap(_ element: XCUIElement, _ name: String) {
            if element.waitForExistence(timeout: 3) { element.tap() } else { screens.append(["screen": "missing \(name)"]) }
        }
        /// Each part starts the app again, so that a step that fails costs only its own part.
        func start(_ tab: String? = nil) {
            app.launch()
            if let tab { tap(app.tabBars.buttons[tab], tab) }
        }
        continueAfterFailure = true
        start()
        try record("teas", ["add hittable": app.buttons["Add"].isHittable, "cells": app.cells.count, "navigation bars": app.navigationBars.count])
        tap(app.staticTexts["Ceylon"], "Ceylon")
        try record("tea")
        tap(app.navigationBars.buttons.element(boundBy: 0), "back")
        try record("back")
        app.cells.containing(.staticText, identifier: "Assam").firstMatch.swipeLeft()
        try record("swiped")
        tap(app.buttons["Delete"], "Delete")
        try record("alert", ["add exists": app.buttons["Add"].exists, "add hittable": app.buttons["Add"].exists && app.buttons["Add"].isHittable])
        tap(app.alerts["Delete Tea?"].buttons["Cancel"], "Cancel in the alert")
        try record("after the alert")
        start()
        tap(app.buttons["Add"], "Add")
        let name = app.textFields["Name"]
        _ = name.waitForExistence(timeout: 3)
        try record("sheet", ["ceylon exists": app.staticTexts["Ceylon"].exists, "focus": "\(name.value(forKey: "hasKeyboardFocus") ?? "nil")", "value": "\(name.value ?? "nil")",
                             "bars": app.navigationBars.allElementsBoundByIndex.map(\.identifier), "keyboards": app.keyboards.count])
        tap(name, "Name")
        name.typeText("Earl Grey")
        try record("typed", ["value": "\(name.value ?? "nil")"])
        name.tap()
        name.doubleTap()
        name.typeText("Lady")
        try record("typed over", ["value": "\(name.value ?? "nil")"])
        name.typeText(" Blue and a long name that fills the row")
        name.doubleTap()
        name.typeText("Lord")
        try record("typed over a long name", ["value": "\(name.value ?? "nil")"])
        tap(app.buttons["Save"], "Save")
        try record("saved")
        tap(app.buttons["Edit"], "Edit")
        try record("editing")
        tap(app.buttons["Done"], "Done")
        start("Order")
        try record("order", ["gift": "\(app.switches["Gift"].value ?? "nil")"])
        tap(app.switches["Gift"], "Gift")
        try record("gift", ["gift": "\(app.switches["Gift"].value ?? "nil")"])
        tap(app.switches["Gift"].switches.firstMatch, "the switch of Gift")
        try record("gift switched", ["gift": "\(app.switches["Gift"].value ?? "nil")"])
        app.switches["Gift"].coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        try record("gift switched back", ["gift": "\(app.switches["Gift"].value ?? "nil")"])
        tap(app.segmentedControls.buttons["Iced"], "Iced")
        let kind = app.textFields["kind"]
        tap(kind, "kind")
        kind.typeText("X\(XCUIKeyboardKey.delete.rawValue)Y")
        try record("kind", ["value": "\(kind.value ?? "nil")"])
        kind.typeText("\n")
        try record("returned", ["keyboards": app.keyboards.count])
        start("Order")
        tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Size'")).firstMatch, "Size")
        try record("size")
        tap(app.buttons["Large"], "Large")
        start("Order")
        tap(app.datePickers.firstMatch, "day")
        try record("day")
        start("Order")
        tap(app.buttons["Color"], "Color")
        try record("color")
        app.terminate()
        start("More")
        try record("more", ["line 29 exists": app.staticTexts["Line 29"].exists, "line 29 hittable": app.staticTexts["Line 29"].exists && app.staticTexts["Line 29"].isHittable])
        tap(app.buttons["Menu"], "Menu")
        try record("menu", ["ask exists": app.buttons["Ask"].exists, "ask hittable": app.buttons["Ask"].isHittable])
        tap(app.buttons["First"], "First")
        tap(app.staticTexts["Tapped text"], "Tapped text")
        try record("tapped", ["said": app.staticTexts["said"].label])
        start("More")
        tap(app.buttons["Ask"], "Ask")
        try record("dialog", ["cover exists": app.buttons["Cover"].exists, "cover hittable": app.buttons["Cover"].isHittable])
        tap(app.buttons["Black"], "Black")
        tap(app.buttons["Cover"], "Cover")
        try record("cover", ["ask exists": app.buttons["Ask"].exists])
        tap(app.buttons["Uncover"], "Uncover")
        start("More")
        app.swipeUp()
        try record("swiped up")
        let speeds: [(String, XCUIGestureVelocity)] = [("slowly", .slow), ("fast", .fast), ("at 1000", 1000)]
        for (name, speed) in speeds {
            start("More")
            app.swipeUp(velocity: speed)
            try record("swiped up \(name)")
        }
        start("More")
        app.staticTexts["Line 5"].swipeUp()
        try record("swiped a line up")
        app.swipeUp()
        app.swipeUp()
        tap(app.staticTexts["Tapped text"], "Tapped text out of view")
        try record("tapped out of view", ["said": app.staticTexts["said"].label])
        start("More")
        tap(app.staticTexts["Line 25"], "Line 25 out of view")
        try record("tapped below the screen")
        start("More")
        tap(app.buttons["Warn"], "Warn")
        app.staticTexts["Tapped text"].tap()
        try record("tapped under an alert with one button", ["alerts": app.alerts.count, "said": app.staticTexts["said"].label])
        start("More")
        tap(app.buttons["Warn"], "Warn")
        app.staticTexts["Tapped text"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        try record("tapped a place under an alert", ["alerts": app.alerts.count, "said": app.staticTexts["said"].label])
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: 201, dy: 254)).tap()
        try record("tapped a place of the app under an alert", ["alerts": app.alerts.count, "said": app.staticTexts["said"].label])
        start()
        app.cells.containing(.staticText, identifier: "Assam").firstMatch.swipeLeft()
        tap(app.buttons["Delete"], "Delete")
        app.buttons["Add"].tap()
        try record("tapped under an alert with two buttons", ["alerts": app.alerts.count, "assam": app.staticTexts["Assam"].exists])
        try save()
    }
}
