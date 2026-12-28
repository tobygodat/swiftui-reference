import SwiftUI
import UIKit

func show(_ name: String, _ numbers: [Double]) {
    print("\(name) | " + numbers.map { String(format: "%.4f", $0) }.joined(separator: " "))
}
let times = [0, 0.05, 0.1, 0.2, 0.3, 0.5, 0.8, 1.2]

let springs: [(String, Spring)] = [
    ("spring", Spring()), ("snappy", .snappy), ("bouncy", .bouncy), ("0.6 0.4", Spring(duration: 0.6, bounce: 0.4)), ("0.6 -0.4", Spring(duration: 0.6, bounce: -0.4)),
]
for (name, spring) in springs {
    show("\(name) settles from rest, moving, coarse", [
        spring.settlingDuration(target: 100.0, initialVelocity: 0, epsilon: 0.001), spring.settlingDuration(target: 100.0, initialVelocity: 500, epsilon: 0.001),
        spring.settlingDuration(target: 100.0, initialVelocity: 0, epsilon: 1)])
    show("\(name) force", [spring.force(target: 100.0, position: 0, velocity: 0), spring.force(target: 100.0, position: 50, velocity: 200), spring.force(target: 0.0, position: 50, velocity: -200)])
    var value = 0.0, velocity = 0.0, seen: [Double] = []
    for frame in 0..<60 {
        spring.update(value: &value, velocity: &velocity, target: frame < 12 ? 100 : 0, deltaTime: 1.0 / 60)
        if frame % 6 == 5 { seen += [value, velocity] }
    }
    show("\(name) turned at 0.2 s, value and velocity", seen)
    show("\(name) from 30 at 200", times.map { 30 + spring.value(target: 70.0, initialVelocity: 200, time: $0) })
}

print("# UIKit")
show("deceleration normal fast", [UIScrollView.DecelerationRate.normal.rawValue, UIScrollView.DecelerationRate.fast.rawValue])
let animation = CASpringAnimation(keyPath: "position.x")
show("CASpringAnimation mass stiffness damping velocity duration settling", [animation.mass, animation.stiffness, animation.damping, animation.initialVelocity, animation.duration, animation.settlingDuration])
for (mass, stiffness, damping) in [(1.0, 300.0, 20.0), (1, 100, 10), (2, 100, 40), (1, 100, 0.5)] as [(CGFloat, CGFloat, CGFloat)] {
    animation.mass = mass; animation.stiffness = stiffness; animation.damping = damping
    show("CASpringAnimation \(Int(mass)) \(Int(stiffness)) \(damping) settling", [animation.settlingDuration])
}
for (duration, bounce) in [(0.5, 0.0), (0.5, 0.3), (1, -0.3)] as [(Double, CGFloat)] {
    let spring = CASpringAnimation(perceptualDuration: duration, bounce: bounce)
    show("perceptual \(duration) \(bounce) mass stiffness damping settling", [spring.mass, spring.stiffness, spring.damping, spring.settlingDuration])
}
for ratio in [0.3, 0.7, 1.0] {
    let animator = UIViewPropertyAnimator(duration: 0, timingParameters: UISpringTimingParameters(dampingRatio: ratio))
    show("UISpringTimingParameters ratio \(ratio) duration", [animator.duration])
}
let stiff = UIViewPropertyAnimator(duration: 0, timingParameters: UISpringTimingParameters(mass: 1, stiffness: 200, damping: 15, initialVelocity: .zero))
show("UISpringTimingParameters 1 200 15 duration", [stiff.duration])
