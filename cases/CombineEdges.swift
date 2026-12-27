import Combine
import Foundation

struct Broken: Error {}

func watch<P: Publisher>(_ name: String, _ publisher: P) -> AnyCancellable {
    publisher.sink { print("\(name) finished: \($0)") } receiveValue: { print("\(name) \($0)") }
}

final class Log: TextOutputStream, Sendable {
    func write(_ text: String) {
        for line in text.split(separator: "\n") { print(line) }
    }
}
nonisolated let log = Log()

func logged<P: Publisher, Q: Publisher>(_ name: String, _ source: P, _ operate: (Publishers.Print<P>) -> Q) {
    print("## \(name)")
    let watching = watch("got", operate(source.print("up", to: log)))
    print("cancel")
    watching.cancel()
}

print("# another publisher ends without a value")
for name in ["prefix", "drop"] {
    for fails in [false, true] {
        print("## \(name), \(fails ? "fails" : "finishes")")
        let values = PassthroughSubject<Int, Broken>(), signal = PassthroughSubject<Void, Broken>()
        let source = values.print("up", to: log)
        let watching = name == "prefix"
            ? watch("got", source.prefix(untilOutputFrom: signal))
            : watch("got", source.drop(untilOutputFrom: signal))
        values.send(1)
        signal.send(completion: fails ? .failure(Broken()) : .finished)
        values.send(2)
        values.send(completion: .finished)
        watching.cancel()
    }
}

print("# order of subscriptions")
do {
    let signal = PassthroughSubject<Void, Never>()
    logged("flatMap", [1, 2].publisher) { $0.flatMap { Just($0 * 10).print("inner", to: log) }.print("down", to: log) }
    logged("flatMap one at a time", [1, 2].publisher) { $0.flatMap(maxPublishers: .max(1)) { Just($0 * 10) }.print("down", to: log) }
    logged("prefix until", [1, 2].publisher) { $0.prefix(untilOutputFrom: signal.print("signal", to: log)).print("down", to: log) }
    logged("drop until", [1, 2].publisher) { $0.drop(untilOutputFrom: signal.print("signal", to: log)).print("down", to: log) }
    logged("zip", [1, 2].publisher) { $0.zip([3, 4].publisher.print("other", to: log)).map { "\($0)" }.print("down", to: log) }
    logged("combineLatest", [1, 2].publisher) { $0.combineLatest([3, 4].publisher.print("other", to: log)).map { "\($0)" }.print("down", to: log) }
    logged("merge", [1, 2].publisher) { $0.merge(with: [3, 4].publisher.print("other", to: log)).print("down", to: log) }
    logged("append", [1, 2].publisher) { $0.append([3].publisher.print("other", to: log)).print("down", to: log) }
    logged("switchToLatest", [1, 2].publisher) { $0.map { Just($0 * 10).print("inner", to: log) }.switchToLatest().print("down", to: log) }
}

print("# one side fails")
do {
    func fail(_ name: String, _ join: (Publishers.Print<PassthroughSubject<Int, Broken>>, Publishers.Print<PassthroughSubject<Int, Broken>>) -> AnyPublisher<String, Broken>) {
        print("## \(name)")
        let left = PassthroughSubject<Int, Broken>(), right = PassthroughSubject<Int, Broken>()
        let watching = watch("got", join(left.print("left", to: log), right.print("right", to: log)))
        left.send(1)
        right.send(2)
        right.send(completion: .failure(Broken()))
        left.send(3)
        print("cancel")
        watching.cancel()
        left.send(4)
    }
    fail("flatMap") { left, right in left.flatMap { _ in right }.map(String.init).eraseToAnyPublisher() }
    fail("switchToLatest") { left, right in left.map { _ in right }.switchToLatest().map(String.init).eraseToAnyPublisher() }
    fail("zip") { $0.zip($1).map { "\($0)" }.eraseToAnyPublisher() }
    fail("combineLatest") { $0.combineLatest($1).map { "\($0)" }.eraseToAnyPublisher() }
    fail("merge") { $0.merge(with: $1).map(String.init).eraseToAnyPublisher() }
}

print("# requests and cancels seen upstream")
do {
    let four = [1, 2, 3, 4].publisher
    let failing = four.tryMap { if $0 == 3 { throw Broken() }; return $0 }
    logged("map", four) { $0.map { $0 } }
    logged("compactMap", four) { $0.compactMap { $0 == 2 ? nil : $0 } }
    logged("filter", four) { $0.filter { $0 != 2 } }
    logged("tryMap", four) { $0.tryMap { if $0 == 3 { throw Broken() }; return $0 } }
    logged("removeDuplicates", [1, 1, 2].publisher) { $0.removeDuplicates() }
    logged("scan", four) { $0.scan(0, +) }
    logged("reduce", four) { $0.reduce(0, +) }
    logged("collect", four) { $0.collect() }
    logged("collect 3", four) { $0.collect(3) }
    logged("count", four) { $0.count() }
    logged("dropFirst", four) { $0.dropFirst(2) }
    logged("drop while", four) { $0.drop { $0 < 3 } }
    logged("prefix 2", four) { $0.prefix(2) }
    logged("prefix while", four) { $0.prefix { $0 < 3 } }
    logged("first", four) { $0.first() }
    logged("first where", four) { $0.first { $0 == 2 } }
    logged("last", four) { $0.last() }
    logged("output", four) { $0.output(in: 1...2) }
    logged("contains", four) { $0.contains(2) }
    logged("allSatisfy", four) { $0.allSatisfy { $0 < 2 } }
    logged("min", four) { $0.min() }
    logged("replaceEmpty", Empty<Int, Never>()) { $0.replaceEmpty(with: 9) }
    logged("replaceNil", [1, nil].publisher) { $0.replaceNil(with: 9) }
    logged("ignoreOutput", four) { $0.ignoreOutput() }
    logged("prepend", four) { $0.prepend(0) }
    logged("buffer", four) { $0.buffer(size: 2, prefetch: .keepFull, whenFull: .dropOldest) }
    logged("share", four) { $0.share() }
    logged("catch", failing) { $0.catch { _ in Just(9) } }
    logged("replaceError", failing) { $0.replaceError(with: 9) }
    logged("retry", failing) { $0.retry(1) }
    logged("mapError", failing) { $0.mapError { $0 } }
    logged("print", four) { $0.print("down", to: log) }
}

print("# cancel while a value is queued")
let queued = PassthroughSubject<Int, Never>()
var delivery: AnyCancellable? = watch("got", queued.receive(on: DispatchQueue.main).print("down", to: log))
queued.send(1)
queued.send(completion: .finished)
delivery?.cancel()
delivery = nil
try? await Task.sleep(for: .seconds(0.2))

print("# failure while a buffer empties")
final class Slow: Subscriber {
    var subscription: (any Subscription)?
    var onValue: () -> Void = {}
    func receive(subscription: any Subscription) { self.subscription = subscription }
    func receive(_ input: Int) -> Subscribers.Demand { print("got \(input)"); onValue(); return .none }
    func receive(completion: Subscribers.Completion<Broken>) { print("got \(completion)") }
}
do {
    let source = PassthroughSubject<Int, Broken>(), slow = Slow()
    slow.onValue = { source.send(completion: .failure(Broken())) }
    source.buffer(size: 5, prefetch: .byRequest, whenFull: .dropOldest).subscribe(slow)
    for value in 1...4 { source.send(value) }
    print("ask for 3")
    slow.subscription?.request(.max(3))
    let ending = PassthroughSubject<Int, Broken>(), idle = Slow()
    ending.buffer(size: 5, prefetch: .byRequest, whenFull: .dropOldest).subscribe(idle)
    ending.send(completion: .finished)
    print("ask for 1")
    idle.subscription?.request(.max(1))
}

print("# scheduler times")
do {
    typealias Time = DispatchQueue.SchedulerTimeType
    let time = Time(DispatchTime(uptimeNanoseconds: 1_000_000)), far = Time(.distantFuture)
    print("to far", time.distance(to: far).magnitude, "from far", far.distance(to: time).magnitude)
    print("multiply", (Time.Stride.nanoseconds(18) * .nanoseconds(2)).magnitude)
    print("seconds", Time.Stride.seconds(1.5).magnitude, Time.Stride.seconds(-1.5).magnitude)
    print("json", String(decoding: try! JSONEncoder().encode([Time.Stride.milliseconds(3)]), as: UTF8.self))
    let timer = Timer.publish(every: 1, tolerance: 0.5, on: .main, in: .common)
    print("timer", timer.interval, timer.tolerance as Any)
}
print("end")
