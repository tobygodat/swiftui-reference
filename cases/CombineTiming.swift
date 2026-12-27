import Combine
import Foundation

func pause(_ seconds: Double) async {
    try? await Task.sleep(for: .seconds(seconds))
}

@MainActor func play(_ name: String, _ operate: (PassthroughSubject<Int, Never>) -> AnyPublisher<String, Never>) async {
    print("# \(name)")
    let subject = PassthroughSubject<Int, Never>()
    let watching = operate(subject).sink { print("finished \($0)") } receiveValue: { print("got \($0)") }
    for value in 1...3 {
        print("send \(value)")
        subject.send(value)
    }
    print("wait")
    await pause(1.5)
    print("send 4")
    subject.send(4)
    print("wait")
    await pause(1.5)
    print("send 5 and finish")
    subject.send(5)
    subject.send(completion: .finished)
    print("wait")
    await pause(1.5)
    watching.cancel()
}

let main = DispatchQueue.main
await play("debounce") { $0.debounce(for: .seconds(0.5), scheduler: main).map(String.init).eraseToAnyPublisher() }
await play("debounce on the run loop") { $0.debounce(for: .seconds(0.5), scheduler: RunLoop.main).map(String.init).eraseToAnyPublisher() }
await play("throttle latest") { $0.throttle(for: .seconds(0.5), scheduler: main, latest: true).map(String.init).eraseToAnyPublisher() }
await play("throttle first") { $0.throttle(for: .seconds(0.5), scheduler: main, latest: false).map(String.init).eraseToAnyPublisher() }
await play("throttle longer than the gaps") { $0.throttle(for: .seconds(2.2), scheduler: main, latest: true).map(String.init).eraseToAnyPublisher() }
await play("delay") { $0.delay(for: .seconds(0.5), scheduler: main).map(String.init).eraseToAnyPublisher() }
await play("timeout") { $0.timeout(.seconds(0.7), scheduler: main).map(String.init).eraseToAnyPublisher() }
await play("timeout not reached") { $0.timeout(.seconds(5), scheduler: main).map(String.init).eraseToAnyPublisher() }
await play("collect by time") { $0.collect(.byTime(main, .seconds(1))).map { "\($0)" }.eraseToAnyPublisher() }
await play("collect by time or count") { $0.collect(.byTimeOrCount(main, .seconds(1), 2)).map { "\($0)" }.eraseToAnyPublisher() }
await play("measure interval") {
    $0.measureInterval(using: main).map { $0.magnitude > 1_000_000_000 ? "long" : "short" }.eraseToAnyPublisher()
}

print("# timer")
var ticks = 0
let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect().sink { _ in
    ticks += 1
    if ticks <= 2 { print("tick \(ticks)") }
}
print("connected")
await pause(1.8)
timer.cancel()
let seen = ticks
await pause(1)
print("ticks after cancel", ticks - seen)

print("# cancel before the time comes")
let source = PassthroughSubject<Int, Never>()
var waiting: AnyCancellable? = source.debounce(for: .seconds(0.3), scheduler: main).sink { print("got \($0)") }
source.send(1)
waiting?.cancel()
waiting = nil
await pause(1)
print("end")
