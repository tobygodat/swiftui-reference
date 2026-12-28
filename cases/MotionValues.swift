import SwiftUI

func show(_ name: String, _ numbers: [Double]) {
    print("\(name) | " + numbers.map { String(format: "%.4f", $0) }.joined(separator: " "))
}
let times = [0, 0.05, 0.1, 0.2, 0.3, 0.5, 0.8, 1.2]

let springs: [(String, Spring)] = [
    ("spring", Spring()), ("smooth", .smooth), ("snappy", .snappy), ("bouncy", .bouncy),
    ("0.6 0.4", Spring(duration: 0.6, bounce: 0.4)), ("0.6 -0.4", Spring(duration: 0.6, bounce: -0.4)),
    ("response", Spring(response: 0.4, dampingRatio: 0.5)), ("mass", Spring(mass: 2, stiffness: 100, damping: 10)),
    ("settling", Spring(settlingDuration: 1, dampingRatio: 0.8)),
]
for (name, spring) in springs {
    show("\(name) numbers", [spring.duration, spring.bounce, spring.mass, spring.stiffness, spring.damping, spring.response, spring.dampingRatio, spring.settlingDuration])
    show("\(name) value", times.map { spring.value(target: 100.0, initialVelocity: 0, time: $0) })
    show("\(name) thrown", times.map { spring.value(target: 100.0, initialVelocity: 500, time: $0) })
    show("\(name) velocity", times.map { spring.velocity(target: 100.0, initialVelocity: 0, time: $0) })
}
let unit: [(String, UnitCurve)] = [
    ("linear", .linear), ("easeIn", .easeIn), ("easeOut", .easeOut), ("easeInOut", .easeInOut), ("circularEaseIn", .circularEaseIn),
    ("circularEaseOut", .circularEaseOut), ("circularEaseInOut", .circularEaseInOut), ("inverse", .easeIn.inverse),
    ("bezier", .bezier(startControlPoint: UnitPoint(x: 0.2, y: 1.4), endControlPoint: UnitPoint(x: 0.6, y: -0.2))),
]
for (name, curve) in unit {
    show("unit \(name)", [-0.5, 0, 0.1, 0.25, 0.5, 0.75, 0.9, 1, 1.5].map { curve.value(at: $0) })
    show("unit \(name) velocity", [0.1, 0.5, 0.9].map { curve.velocity(at: $0) })
}

struct Pose { var x = 0.0, scale = 1.0, angle = Angle.zero }
let track = KeyframeTimeline(initialValue: Pose()) {
    KeyframeTrack(\.x) {
        LinearKeyframe(100, duration: 0.4)
        CubicKeyframe(50, duration: 0.4)
        CubicKeyframe(80, duration: 0.4)
    }
    KeyframeTrack(\.scale) {
        SpringKeyframe(2, duration: 0.3, spring: .bouncy)
        MoveKeyframe(0.5)
        LinearKeyframe(1, duration: 0.5, timingCurve: .easeInOut)
    }
    KeyframeTrack(\.angle) {
        CubicKeyframe(.degrees(90), duration: 0.2)
        SpringKeyframe(.zero)
    }
}
show("track duration", [track.duration])
for step in 0...15 {
    let time = Double(step) / 10, pose = track.value(time: time)
    show(String(format: "track %.1f", time), [pose.x, pose.scale, pose.angle.degrees])
}
let single = KeyframeTimeline(initialValue: 0.0) {
    CubicKeyframe(10, duration: 1)
    CubicKeyframe(0, duration: 1)
    CubicKeyframe(20, duration: 1, startVelocity: 0, endVelocity: 0)
}
show("cubic", (0...12).map { single.value(time: Double($0) / 4) })

let plain = EnvironmentValues()
func shade(_ color: Color) -> [Double] {
    let c = color.resolve(in: plain)
    return [c.red, c.green, c.blue, c.opacity].map(Double.init)
}
var from = Color(red: 1, green: 0, blue: 0).resolve(in: plain), to = Color(red: 0, green: 0, blue: 1, opacity: 0.5).resolve(in: plain)
var step = to.animatableData
step -= from.animatableData
step.scale(by: 0.5)
var half = from
half.animatableData += step
show("half red blue", shade(Color(half)))
show("mixed", shade(Color(red: 1, green: 0, blue: 0).mix(with: Color(red: 0, green: 0, blue: 1), by: 0.5)))
show("mixed device", shade(Color(red: 1, green: 0, blue: 0).mix(with: Color(red: 0, green: 0, blue: 1), by: 0.5, in: .device)))
