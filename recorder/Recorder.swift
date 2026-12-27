import SwiftUI
import UIKit

struct Node: Equatable {
    var kind: String
    var label: String
    var value: String
    var enabled: Bool
    var frame: CGRect
    var object: NSObject?

    static func == (a: Node, b: Node) -> Bool {
        (a.kind, a.label, a.value, a.enabled, a.frame) == (b.kind, b.label, b.value, b.enabled, b.frame)
    }

    var json: [String: Any] {
        ["kind": kind, "label": label, "value": value, "enabled": enabled,
         "frame": [frame.minX, frame.minY, frame.width, frame.height].map { (Double($0) * 100).rounded() / 100 }]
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
        func visit(_ object: NSObject, inBar: Bool) {
            guard seen.insert(ObjectIdentifier(object)).inserted else { return }
            kept.append(object)
            if object.accessibilityElementsHidden { return }
            var inBar = inBar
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
                let selected = kind == "button" && traits.contains(.selected) ? "selected" : ""
                found.append(Node(kind: kind, label: label, value: object.accessibilityValue ?? selected,
                                  enabled: !traits.contains(.notEnabled),
                                  frame: window.convert(object.accessibilityFrame, from: window.screen.coordinateSpace),
                                  object: object))
                return
            }
            for case let child as NSObject in object.accessibilityElements ?? [] { visit(child, inBar: inBar) }
            guard let view = object as? UIView else { return }
            let before = found.count + fields.count + switches.count
            for modal in view.subviews.reversed() where modal.accessibilityViewIsModal {
                visit(modal, inBar: inBar)
                if found.count + fields.count + switches.count > before { return }
            }
            view.subviews.forEach { visit($0, inBar: inBar) }
        }
        visit(window, inBar: false)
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

    func settle() async {
        try? await Task.sleep(for: .seconds(0.7))
        var last = autoreleasepool { nodes() }, same = 0
        for _ in 0..<40 {
            try? await Task.sleep(for: .seconds(0.1))
            let now = autoreleasepool { nodes() }
            same = now == last ? same + 1 : 0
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

    func record(_ command: [String]?, _ error: String?) {
        autoreleasepool {
            var step: [String: Any] = ["step": steps.count, "printed": printed(), "nodes": nodes().map(\.json)]
            if let command { step["command"] = command }
            if let error { step["error"] = error }
            steps.append(step)
        }
    }

    func perform(_ command: [String]) -> String? {
        autoreleasepool {
            let all = nodes(), shown = all.map { $0.kind == "field" && $0.value != "" ? $0.value : $0.label }
            guard command.count == (["value", "enter"].contains(command[0]) ? 3 : 2) else { return "Malformed step" }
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
                let hits = all.filter { $0.label == command[1] && $0.enabled && ["button", "toggle"].contains($0.kind) }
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
                if command[1] == "Back", let stack = navigationController(in: window) {
                    stack.popViewController(animated: true)
                    return nil
                }
                return "Activation refused by \(command[1]), \(type(of: hits[0].object!))"
            case "enter":
                let hits = all.filter { $0.kind == "field" && $0.label == command[1] }
                guard hits.count == 1, let field = hits[0].object as? UITextField else {
                    return "\(hits.count) fields named \(command[1])"
                }
                field.becomeFirstResponder()
                field.selectAll(nil)
                field.insertText(command[2])
                field.resignFirstResponder()
                return nil
            default:
                return "Unknown step \(command[0])"
            }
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
        for command in commands {
            let error = perform(command)
            await settle()
            record(command, error)
            if error != nil { break }
        }
        let result: [String: Any] = [
            "steps": steps, "window": [window.bounds.width, window.bounds.height], "scale": window.screen.scale]
        try! JSONSerialization.data(withJSONObject: result)
            .write(to: documents.appending(path: "result.json"), options: .atomic)
        exit(0)
    }
}
