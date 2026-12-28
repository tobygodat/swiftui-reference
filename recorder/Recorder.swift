import SwiftUI
import UIKit

struct Node: Equatable {
    var kind: String
    var label: String
    var value: String
    var enabled: Bool
    var frame: CGRect
    var object: NSObject?
    var actions: [UIAccessibilityCustomAction] = []
    var actionNames: [String] = []
    var cell: UICollectionViewCell?

    static func == (a: Node, b: Node) -> Bool {
        (a.kind, a.label, a.value, a.enabled, a.frame) == (b.kind, b.label, b.value, b.enabled, b.frame)
            && a.actionNames == b.actionNames
    }

    var json: [String: Any] {
        var row: [String: Any] = [
            "kind": kind, "label": label, "value": value, "enabled": enabled,
            "frame": [frame.minX, frame.minY, frame.width, frame.height].map { (Double($0) * 100).rounded() / 100 }]
        if !actionNames.isEmpty { row["actions"] = actionNames }
        return row
    }
}

@_cdecl("recorder_start") func recorderStart() {
    Task { @MainActor in await Recorder().run() }
}

@MainActor final class Recorder {
    let documents = URL.documentsDirectory
    var window: UIWindow!
    var steps: [[String: Any]] = []
    var linesSeen = 0

    func nodes() -> [Node] {
        var found: [Node] = [], fields: [UITextField] = [], switches: [UISwitch] = []
        var seen = Set<ObjectIdentifier>(), kept: [NSObject] = []
        func visit(_ object: NSObject, inBar: Bool, cell: UICollectionViewCell?, actions: [UIAccessibilityCustomAction]) {
            guard seen.insert(ObjectIdentifier(object)).inserted else { return }
            kept.append(object)
            if object.accessibilityElementsHidden { return }
            var inBar = inBar
            let cell = object as? UICollectionViewCell ?? cell
            let actions = (cell == nil ? [] : actions) + (object.accessibilityCustomActions ?? [])
            if let view = object as? UIView {
                if view.isHidden || view.alpha == 0 { return }
                if let field = view as? UITextField { fields.append(field); return }
                if let control = view as? UISwitch { switches.append(control); return }
                inBar = inBar || view is UINavigationBar
            }
            if object.isAccessibilityElement, let label = object.accessibilityLabel, !label.isEmpty {
                let traits = object.accessibilityTraits
                let kind = traits.contains(.button) ? "button" : inBar ? "title"
                    : traits.contains(.staticText) ? "text" : traits.contains(.image) ? "image" : "element"
                let selected = traits.contains(.selected) ? "selected" : ""
                var names: [String] = []
                for action in actions where !names.contains(action.name) { names.append(action.name) }
                found.append(Node(kind: kind, label: label, value: object.accessibilityValue ?? selected,
                                  enabled: !traits.contains(.notEnabled),
                                  frame: window.convert(object.accessibilityFrame, from: window.screen.coordinateSpace),
                                  object: object, actions: actions, actionNames: names, cell: cell))
                return
            }
            for case let child as NSObject in object.accessibilityElements ?? [] { visit(child, inBar: inBar, cell: cell, actions: actions) }
            guard let view = object as? UIView else { return }
            let before = found.count + fields.count + switches.count
            for modal in view.subviews.reversed() where modal.accessibilityViewIsModal {
                visit(modal, inBar: inBar, cell: cell, actions: actions)
                if found.count + fields.count + switches.count > before { return }
            }
            view.subviews.forEach { visit($0, inBar: inBar, cell: cell, actions: actions) }
        }
        visit(window, inBar: false, cell: nil, actions: [])
        for control in switches {
            let frame = control.convert(control.bounds, to: window)
            let near = found.indices.filter { abs(found[$0].frame.midY - frame.midY) < 2 }
            let value = control.isOn ? "on" : "off"
            if near.count == 1 {
                found[near[0]].kind = "toggle"
                found[near[0]].value = value
                found[near[0]].object = control
            } else {
                found.append(Node(kind: "toggle", label: control.accessibilityLabel ?? "", value: value,
                                  enabled: control.isEnabled, frame: frame, object: control))
            }
        }
        for control in shown(UISegmentedControl.self, in: window) {
            let frame = control.convert(control.bounds, to: window)
            let segments = found.indices.filter { frame.contains(CGPoint(x: found[$0].frame.midX, y: found[$0].frame.midY)) }
                .sorted { found[$0].frame.minX < found[$1].frame.minX }
            if segments.count == control.numberOfSegments, segments.indices.contains(control.selectedSegmentIndex) {
                found[segments[control.selectedSegmentIndex]].value = "selected"
            }
        }
        for dots in shown(UIPageControl.self, in: window) where dots.numberOfPages > 0 {
            found.append(Node(kind: "element", label: "page dots", value: "\(dots.currentPage + 1) of \(dots.numberOfPages)",
                              enabled: dots.isEnabled, frame: dots.convert(dots.bounds, to: window), object: dots))
        }
        for field in fields {
            found.append(Node(kind: "field", label: field.placeholder ?? "", value: field.text ?? "",
                              enabled: field.isEnabled, frame: field.convert(field.bounds, to: window), object: field))
        }
        if let hidden = found.firstIndex(where: { $0.label == "Back" && !$0.enabled }),
           let back = found.firstIndex(where: { $0.enabled && $0.kind == "button" && $0.frame.contains(found[hidden].frame) }) {
            found[back].value = found[back].label
            found[back].label = "Back"
            found.remove(at: hidden)
        }
        return found.sorted {
            abs($0.frame.midY - $1.frame.midY) > 2 ? $0.frame.midY < $1.frame.midY : $0.frame.minX < $1.frame.minX
        }
    }

    func navigationController(in view: UIView) -> UINavigationController? {
        if let bar = view as? UINavigationBar, bar.window != nil { return bar.delegate as? UINavigationController }
        return view.subviews.lazy.compactMap { self.navigationController(in: $0) }.first
    }

    func scrollView(in view: UIView) -> UIScrollView? {
        if view.isHidden || view.alpha == 0 { return nil }
        if let scroll = view as? UIScrollView, scroll.isScrollEnabled, limits(scroll).y != 0 || limits(scroll).x != 0 { return scroll }
        return view.subviews.lazy.compactMap { self.scrollView(in: $0) }.first
    }

    func limits(_ scroll: UIScrollView) -> CGPoint {
        let inset = scroll.adjustedContentInset
        return CGPoint(x: max(0, scroll.contentSize.width + inset.left + inset.right - scroll.bounds.width),
                       y: max(0, scroll.contentSize.height + inset.top + inset.bottom - scroll.bounds.height))
    }

    func shown<Kind: UIView>(_ kind: Kind.Type, in view: UIView) -> [Kind] {
        if view.isHidden || view.alpha == 0 { return [] }
        if let found = view as? Kind { return [found] }
        return view.subviews.flatMap { shown(kind, in: $0) }
    }

    /// The control whose middle is nearest the middle of the element, in the same row.
    func control<Kind: UIView>(_ kind: Kind.Type, beside node: Node) -> Kind? {
        shown(kind, in: window).map { ($0, $0.convert($0.bounds, to: window)) }
            .filter { abs($0.1.midY - node.frame.midY) < max($0.1.height, node.frame.height) / 2 }
            .min { abs($0.1.midY - node.frame.midY) < abs($1.1.midY - node.frame.midY) }?.0
    }

    func select(_ path: IndexPath, in list: UICollectionView) {
        let several = list.isEditing ? list.allowsMultipleSelectionDuringEditing : list.allowsMultipleSelection
        guard list.isEditing ? list.allowsSelectionDuringEditing : list.allowsSelection,
              list.delegate?.collectionView?(list, shouldHighlightItemAt: path) ?? true else { return }
        let before = list.indexPathsForSelectedItems ?? []
        if several, before.contains(path) {
            guard list.delegate?.collectionView?(list, shouldDeselectItemAt: path) ?? true else { return }
            list.deselectItem(at: path, animated: false)
            list.delegate?.collectionView?(list, didDeselectItemAt: path)
            return
        }
        guard list.delegate?.collectionView?(list, shouldSelectItemAt: path) ?? true else { return }
        if !several {
            for old in before where old != path {
                list.deselectItem(at: old, animated: false)
                list.delegate?.collectionView?(list, didDeselectItemAt: old)
            }
        }
        list.selectItem(at: path, animated: false, scrollPosition: [])
        list.delegate?.collectionView?(list, didSelectItemAt: path)
    }

    /// iOS sometimes adds the two buttons of a stepper to accessibility after the rest of the screen.
    func steppersReady(_ nodes: [Node]) -> Bool {
        shown(UIStepper.self, in: window).allSatisfy { stepper in
            let frame = stepper.convert(stepper.bounds, to: window)
            return nodes.contains { $0.kind == "button" && $0.frame.intersects(frame) }
        }
    }

    func settle() async {
        try? await Task.sleep(for: .seconds(0.7))
        var last = autoreleasepool { nodes() }, same = 0
        for _ in 0..<40 {
            try? await Task.sleep(for: .seconds(0.1))
            let now = autoreleasepool { nodes() }
            same = now == last && steppersReady(now) ? same + 1 : 0
            if same == 10 { return }
            last = now
        }
    }

    func printed() -> [String] {
        let text = (try? String(contentsOf: documents.appending(path: "printed.txt"), encoding: .utf8)) ?? ""
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false).dropLast().map(String.init)
        defer { linesSeen = lines.count }
        return Array(lines.dropFirst(linesSeen))
    }

    func record(_ command: [String]?, _ error: String?, color: String? = nil) {
        autoreleasepool {
            var step: [String: Any] = ["step": steps.count, "printed": printed(), "nodes": nodes().map(\.json)]
            if let command { step["command"] = command }
            if let error { step["error"] = error }
            if let color { step["color"] = color }
            steps.append(step)
        }
    }

    func perform(_ command: [String]) -> String? {
        autoreleasepool {
            let all = nodes(), shown = all.map { $0.kind == "field" && $0.value != "" ? $0.value : $0.label }
            guard command.count == (["value", "enter", "action", "slide", "adjust", "pick"].contains(command[0]) ? 3 : 2) || command[0] == "tap" && command.count == 3 else { return "Malformed step" }
            switch command[0] {
            case "expect":
                return shown.contains(command[1]) ? nil : "Expected \"\(command[1])\", screen shows \(shown)"
            case "absent":
                return shown.contains(command[1]) ? "\"\(command[1])\" is on the screen" : nil
            case "value":
                let hits = all.filter { $0.label == command[1] && ["toggle", "field"].contains($0.kind) }
                guard hits.count == 1 else { return "\(hits.count) controls named \(command[1])" }
                return hits[0].value == command[2] ? nil : "Expected \"\(command[2])\", got \"\(hits[0].value)\""
            case "tap":
                var hits = all.filter { $0.label == command[1] && $0.enabled
                    && (["button", "toggle"].contains($0.kind) || $0.object?.accessibilityTraits.contains(.link) == true) }
                if command.count == 3, let place = Int(command[2]), hits.indices.contains(place - 1) { hits = [hits[place - 1]] }
                guard hits.count == 1 else { return "\(hits.count) enabled controls named \(command[1])" }
                if let control = hits[0].object as? UISwitch {
                    control.setOn(!control.isOn, animated: false)
                    control.sendActions(for: .valueChanged)
                    return nil
                }
                if hits[0].object!.accessibilityActivate() { return nil }
                var view = hits[0].object as? UIView
                while let inside = view {
                    if let control = inside as? UIControl, control.allControlEvents.contains(.touchUpInside) {
                        control.sendActions(for: .touchUpInside)
                        return nil
                    }
                    if let bar = inside as? UITabBar, let tabs = bar.delegate as? UITabBarController,
                       let index = bar.items?.firstIndex(where: { $0.title == command[1] }) {
                        tabs.selectedIndex = index
                        return nil
                    }
                    view = inside.superview
                }
                if let bar = navigationController(in: window)?.topViewController?.navigationItem,
                   let item = (bar.leadingItemGroups + bar.trailingItemGroups).flatMap(\.barButtonItems)
                       .first(where: { $0.title == command[1] }), let action = item.action {
                    UIApplication.shared.sendAction(action, to: item.target, from: item, for: nil)
                    return nil
                }
                if command[1] == "Back", let stack = navigationController(in: window) {
                    stack.popViewController(animated: true)
                    return nil
                }
                return "Activation refused by \(command[1]), \(type(of: hits[0].object!))"
            case "enter":
                let editors = all.filter { $0.kind != "field" && $0.label == command[1] }
                if editors.count == 1, let editor = editors[0].object as? UITextView ?? control(UITextView.self, beside: editors[0]) {
                    editor.becomeFirstResponder()
                    editor.selectAll(nil)
                    editor.insertText(command[2])
                    editor.resignFirstResponder()
                    return nil
                }
                let hits = all.filter { $0.kind == "field" && $0.label == command[1] }
                guard hits.count == 1, let field = hits[0].object as? UITextField else {
                    return "\(hits.count) fields named \(command[1])"
                }
                field.becomeFirstResponder()
                field.selectAll(nil)
                field.insertText(command[2])
                field.resignFirstResponder()
                return nil
            case "scroll":
                guard let points = Double(command[1]) else { return "Malformed step" }
                guard let scroll = scrollView(in: window) else { return "Nothing on the screen can scroll" }
                let far = limits(scroll), inset = scroll.adjustedContentInset
                var offset = scroll.contentOffset
                if far.y > 0 {
                    offset.y = min(max(offset.y + points, -inset.top), far.y - inset.top)
                } else {
                    offset.x = min(max(offset.x + points, -inset.left), far.x - inset.left)
                }
                scroll.setContentOffset(offset, animated: false)
                return nil
            case "action":
                let hits = all.filter { $0.label == command[1] }
                guard hits.count == 1 else { return "\(hits.count) elements named \(command[1])" }
                guard let action = hits[0].actions.first(where: { $0.name == command[2] }) else {
                    return "\(command[1]) has the actions \(hits[0].actionNames)"
                }
                if let handler = action.actionHandler {
                    return handler(action) ? nil : "\(command[2]) was refused"
                }
                guard let target = action.target as? NSObject else { return "\(command[2]) has no target" }
                _ = target.perform(action.selector, with: action)
                return nil
            case "select":
                let hits = all.filter { $0.label == command[1] }
                guard hits.count == 1 else { return "\(hits.count) elements named \(command[1])" }
                var outside = hits[0].cell?.superview
                while let view = outside, !(view is UICollectionView) { outside = view.superview }
                guard let list = outside as? UICollectionView, let path = hits[0].cell.flatMap({ list.indexPath(for: $0) }) else {
                    return "\(command[1]) is not in a list row"
                }
                select(path, in: list)
                return nil
            case "slide":
                let hits = all.filter { $0.label == command[1] && $0.kind == "element" }
                guard hits.count == 1, let value = Float(command[2]) else { return "\(hits.count) sliders named \(command[1])" }
                guard let slider = hits[0].object as? UISlider ?? control(UISlider.self, beside: hits[0]) else {
                    return "\(command[1]) is no UISlider but \(type(of: hits[0].object!))"
                }
                slider.sendActions(for: .touchDown)
                slider.setValue(slider.minimumValue + value * (slider.maximumValue - slider.minimumValue), animated: false)
                slider.sendActions(for: .valueChanged)
                slider.sendActions(for: .touchUpInside)
                return nil
            case "adjust":
                guard ["up", "down"].contains(command[2]) else { return "Malformed step" }
                let up = command[2] == "up"
                let hits = all.filter { $0.label == command[1] && $0.object?.accessibilityTraits.contains(.adjustable) == true }
                if hits.isEmpty {
                    let half = "\(command[1]), \(up ? "Increment" : "Decrement")"
                    let halves = all.filter { $0.label == half && $0.enabled }
                    guard halves.count == 1 else { return "\(halves.count) enabled controls named \(half)" }
                    guard let stepper = control(UIStepper.self, beside: halves[0]) else { return "\(half) is in no UIStepper" }
                    let next = stepper.value + (up ? stepper.stepValue : -stepper.stepValue)
                    stepper.sendActions(for: .touchDown)
                    if stepper.minimumValue...stepper.maximumValue ~= next {
                        stepper.value = next
                        stepper.sendActions(for: .valueChanged)
                    }
                    stepper.sendActions(for: .touchUpInside)
                    return nil
                }
                guard hits.count == 1, let object = hits[0].object else { return "\(hits.count) adjustable elements named \(command[1])" }
                if up { object.accessibilityIncrement() } else { object.accessibilityDecrement() }
                return nil
            case "pick":
                let hits = all.filter { $0.label == command[1] }
                guard hits.count == 1, let seconds = Double(command[2]) else { return "\(hits.count) elements named \(command[1])" }
                guard let picker = control(UIDatePicker.self, beside: hits[0]) else { return "No date picker beside \(command[1])" }
                picker.setDate(Date(timeIntervalSince1970: seconds), animated: false)
                picker.sendActions(for: .valueChanged)
                return nil
            default:
                return "Unknown step \(command[0])"
            }
        }
    }

    /// When pictures are scored, waits until record.py has looked at this screen.
    func look() async {
        let environment = ProcessInfo.processInfo.environment
        guard environment["LOOK"] != nil else { return }
        let file = URL(filePath: environment["FINGER"]!).appending(path: "screen")
        try! "\(steps.count - 1)".write(to: file, atomically: true, encoding: .utf8)
        for _ in 0..<6000 {
            if !FileManager.default.fileExists(atPath: file.path) { return }
            try? await Task.sleep(for: .seconds(0.05))
        }
    }

    /// Asks record.py for a color of the simulator's screen. `color` takes one pixel, beside the middle of the element or that far from
    /// the top left corner of `screen`. `ink` takes the color in the element's frame that differs most from its most common one.
    /// `line` takes every color across the element's frame, that far below its middle, or across the screen at that height.
    func color(_ command: [String]) async -> (error: String?, color: String?) {
        let numbers = command.dropFirst(2).flatMap { $0.split(separator: " ") }.compactMap { Double($0) }
        let whole = command.count == 2 && command[1] == "screen", box = command[0] == "ink", line = command[0] == "line"
        guard command.count > 1, !whole, numbers.count == (line ? 1 : command.count == 3 ? 2 : 0), !box || command.count == 2, !line || command.count == 3 else { return ("Malformed step", nil) }
        var frame = CGRect.zero
        if command[1] != "screen" {
            let hits = nodes().filter { $0.label == command[1] }
            guard hits.count == 1 else { return ("\(hits.count) elements named \(command[1])", nil) }
            frame = hits[0].frame
        }
        frame = window.convert(frame, to: window.screen.coordinateSpace)
        var places = [frame.midX, frame.midY]
        if numbers.count == 2 { places = [places[0] + numbers[0], places[1] + numbers[1]] }
        if box { places = [frame.minX, frame.minY, frame.maxX, frame.maxY] }
        if line {
            let whole = command[1] == "screen", top = (whole ? 0 : frame.midY) + numbers[0], scale = window.screen.scale
            places = [whole ? 0 : frame.minX, top, whole ? window.screen.bounds.width : frame.maxX, top + 1 / scale, 1]
        }
        let folder = URL(filePath: ProcessInfo.processInfo.environment["FINGER"]!), scale = window.screen.scale
        let file = folder.appending(path: "point"), answer = folder.appending(path: "color")
        let text = places.map { "\(Int($0 * scale))" }.joined(separator: " ")
        do { try text.write(to: file, atomically: true, encoding: .utf8) } catch { return ("\(error)", nil) }
        for _ in 0..<3000 {
            try? await Task.sleep(for: .seconds(0.05))
            if !FileManager.default.fileExists(atPath: file.path) {
                let color = (try? String(contentsOf: answer, encoding: .utf8)) ?? "none"
                return color == "none" ? ("No color there", nil) : (nil, color)
            }
        }
        return ("No answer about a color", nil)
    }

    /// Steps for a real finger, and how many numbers each takes.
    let fingerWords = ["touch": [0, 2], "touch twice": [0], "press": [1], "drag": [2, 3], "pull": [3, 4], "pinch": [2]]

    /// Asks the UI test in `finger` to touch the element, and waits until it has.
    func touch(_ command: [String]) async -> String? {
        let numbers = command.dropFirst(2).flatMap { $0.split(separator: " ") }.compactMap { Double($0) }
        guard command.count > 1, fingerWords[command[0]]!.contains(numbers.count) else { return "Malformed step" }
        let hits = nodes().filter { $0.label == command[1] }
        guard hits.count == 1 else { return "\(hits.count) elements named \(command[1])" }
        let beside = command[0] == "touch" && !numbers.isEmpty ? CGPoint(x: numbers[0], y: numbers[1]) : .zero
        let point = window.convert(CGPoint(x: hits[0].frame.midX + beside.x, y: hits[0].frame.midY + beside.y), to: window.screen.coordinateSpace)
        let file = URL(filePath: ProcessInfo.processInfo.environment["FINGER"]!).appending(path: "touch")
        let words = [command[0]] + ([Double(point.x), Double(point.y)] + numbers).map { "\($0)" }
        do { try words.joined(separator: "|").write(to: file, atomically: true, encoding: .utf8) } catch { return "\(error)" }
        for _ in 0..<600 {
            try? await Task.sleep(for: .seconds(0.1))
            if !FileManager.default.fileExists(atPath: file.path) { return nil }
        }
        return "No touch within a minute"
    }

    /// Waits until the text is on the screen, for at most that many milliseconds.
    func eventually(_ command: [String]) async -> String? {
        guard command.count == 3, let limit = Double(command[2]), limit > 0 else { return "Malformed step" }
        let end = ContinuousClock.now + .milliseconds(limit)
        while true {
            let shown = autoreleasepool { nodes().map { $0.kind == "field" && $0.value != "" ? $0.value : $0.label } }
            if shown.contains(command[1]) { return nil }
            if ContinuousClock.now >= end { return "Expected \"\(command[1])\" within \(command[2]) ms, screen shows \(shown)" }
            try? await Task.sleep(for: .seconds(0.1))
        }
    }

    func run() async {
        while window == nil {
            try? await Task.sleep(for: .seconds(0.1))
            let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
            window = scene?.windows.first { $0.isKeyWindow }
        }
        try? await Task.sleep(for: .seconds(2))
        await settle()
        let input = Data(ProcessInfo.processInfo.environment["STEPS"]!.utf8)
        let commands = try! JSONDecoder().decode([[String]].self, from: input)
        record(nil, nil)
        await look()
        for command in commands {
            if ["color", "ink", "line"].contains(command[0]) {
                let (error, color) = await color(command)
                record(command, error, color: color)
                if error != nil { break }
                continue
            }
            let error = command[0] == "eventually" ? await eventually(command)
                : fingerWords[command[0]] == nil ? perform(command) : await touch(command)
            await settle()
            record(command, error)
            await look()
            if error != nil { break }
        }
        let result: [String: Any] = [
            "steps": steps, "window": [window.bounds.width, window.bounds.height], "scale": window.screen.scale]
        try! JSONSerialization.data(withJSONObject: result)
            .write(to: documents.appending(path: "result.json"), options: .atomic)
        exit(0)
    }
}
