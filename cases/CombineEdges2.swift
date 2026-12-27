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


print("# multiplying scheduler times")
do {
    typealias Queue = DispatchQueue.SchedulerTimeType.Stride
    typealias Loop = RunLoop.SchedulerTimeType.Stride
    print("queue", (Queue.seconds(2) * 3).magnitude, (Queue.seconds(0.5) * 2).magnitude, (Queue.milliseconds(1500) * .milliseconds(500)).magnitude)
    var step = Queue.milliseconds(250)
    step *= 4
    print("queue in place", step.magnitude)
    print("run loop", (Loop.seconds(2) * 3).magnitude, (Loop.seconds(0.5) * 2).magnitude)
    print("queue sum", (Queue.seconds(2) + 3).magnitude, (Queue.seconds(2) - 3).magnitude)
}

print("# after the last value")
do {
    logged("first of one", [1].publisher) { $0.first() }
    logged("first of Just", Just(1)) { $0.first() }
    logged("prefix all", [1, 2].publisher) { $0.prefix(2) }
    logged("output all", [1, 2].publisher) { $0.output(in: 0...1) }
    logged("contains last", [1, 2].publisher) { $0.contains(2) }
    logged("zip shorter", [1, 2, 3].publisher) { $0.zip([4].publisher.print("other", to: log)).map { "\($0)" } }
    logged("merge three", [1].publisher) { $0.merge(with: [2].publisher.print("second", to: log), [3].publisher.print("third", to: log)) }
}

print("# order of subscriptions")
do {
    logged("dropFirst", [1, 2, 3].publisher) { $0.dropFirst(1).print("down", to: log) }
    logged("dropFirst, limited", [1, 2, 3, 4].publisher) { $0.dropFirst(1).flatMap(maxPublishers: .max(1)) { Just($0) }.print("down", to: log) }
    logged("replaceEmpty", [1, 2].publisher) { $0.replaceEmpty(with: 9).print("down", to: log) }
    logged("ignoreOutput", [1, 2].publisher) { $0.ignoreOutput().print("down", to: log) }
    logged("replaceError", [1, 2].publisher) { $0.replaceError(with: 9).print("down", to: log) }
    logged("retry", [1, 2].publisher) { $0.retry(1).print("down", to: log) }
    logged("collect 2", [1, 2, 3].publisher) { $0.collect(2).map { "\($0)" }.print("down", to: log) }
    logged("prefix 1", [1, 2, 3].publisher) { $0.prefix(1).print("down", to: log) }
    logged("scan", [1, 2].publisher) { $0.scan(0, +).print("down", to: log) }
    logged("tryMap", [1, 2].publisher) { $0.tryMap { $0 }.print("down", to: log) }
    logged("share", [1, 2].publisher) { $0.share().print("down", to: log) }
    logged("buffer", [1, 2].publisher) { $0.buffer(size: 5, prefetch: .byRequest, whenFull: .dropOldest).print("down", to: log) }
    logged("autoconnect", [1, 2].publisher) { $0.makeConnectable().autoconnect().print("down", to: log) }
}

print("# handleEvents after the end")
do {
    func events(_ name: String, _ source: PassthroughSubject<Int, Broken>) -> Publishers.HandleEvents<PassthroughSubject<Int, Broken>> {
        source.handleEvents(receiveSubscription: { _ in print("\(name) subscription") }, receiveOutput: { print("\(name) output \($0)") },
                            receiveCompletion: { print("\(name) completion \($0)") }, receiveCancel: { print("\(name) cancel") },
                            receiveRequest: { print("\(name) request \($0)") })
    }
    func fail(_ name: String, _ join: (Publishers.HandleEvents<PassthroughSubject<Int, Broken>>, Publishers.HandleEvents<PassthroughSubject<Int, Broken>>) -> AnyPublisher<String, Broken>) {
        print("## \(name)")
        let left = PassthroughSubject<Int, Broken>(), right = PassthroughSubject<Int, Broken>()
        let watching = watch("got", join(events("left", left), events("right", right)))
        left.send(1)
        right.send(2)
        right.send(completion: .failure(Broken()))
        left.send(3)
        print("cancel")
        watching.cancel()
        left.send(4)
    }
    fail("merge") { $0.merge(with: $1).map(String.init).eraseToAnyPublisher() }
    fail("zip") { $0.zip($1).map { "\($0)" }.eraseToAnyPublisher() }
    fail("flatMap") { left, right in left.flatMap { _ in right }.map(String.init).eraseToAnyPublisher() }
}

print("# flatMap with two inner publishers")
do {
    let source = PassthroughSubject<Int, Broken>()
    let inner = [PassthroughSubject<Int, Broken>(), PassthroughSubject<Int, Broken>()]
    let watching = watch("got", source.print("source", to: log).flatMap { inner[$0].print("inner \($0)", to: log) })
    source.send(0)
    source.send(1)
    inner[0].send(5)
    inner[0].send(completion: .failure(Broken()))
    inner[1].send(6)
    source.send(1)
    source.send(completion: .finished)
    watching.cancel()
}

print("# cancel while values are queued")
for finishes in [false, true] {
    print("## \(finishes ? "finished" : "not finished")")
    let source = PassthroughSubject<Int, Never>()
    let queued = watch("got", source.print("up", to: log).receive(on: DispatchQueue.main).handleEvents(receiveOutput: { print("handled \($0)") }).print("down", to: log))
    let delayed = watch("got delayed", source.delay(for: .seconds(0.1), scheduler: DispatchQueue.main).print("delayed", to: log))
    source.send(1)
    source.send(2)
    if finishes { source.send(completion: .finished) }
    queued.cancel()
    delayed.cancel()
    try? await Task.sleep(for: .seconds(0.4))
}

print("# buffer fails during a value")
do {
    let source = PassthroughSubject<Int, Broken>()
    let watching = source.buffer(size: 9, prefetch: .byRequest, whenFull: .dropOldest).print("down", to: log).sink {
        print("got finished: \($0)")
    } receiveValue: { value in
        print("got \(value)")
        if value == 1 {
            source.send(2)
            source.send(3)
            source.send(completion: .failure(Broken()))
        }
    }
    source.send(1)
    watching.cancel()
}
print("end")
