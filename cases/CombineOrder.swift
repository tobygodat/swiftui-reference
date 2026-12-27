import Combine
import Foundation

final class Settings: ObservableObject {
    @Published var volume = 1
    @Published var name = "a"
}

func watch<P: Publisher>(_ name: String, _ publisher: P) -> AnyCancellable {
    publisher.sink { print("\(name) finished: \($0)") } receiveValue: { print("\(name) \($0)") }
}

print("# subscribers of one subject")
let subject = PassthroughSubject<Int, Never>()
var first: AnyCancellable? = watch("first", subject)
let second = watch("second", subject)
subject.send(1)
first?.cancel()
subject.send(2)
first = watch("third", subject)
subject.send(3)
first = nil
subject.send(4)
subject.send(completion: .finished)
subject.send(5)
let late = watch("late", subject)

print("# send inside a sink")
let loop = PassthroughSubject<Int, Never>()
let outer = loop.sink { value in
    print("outer \(value) begins")
    if value < 3 { loop.send(value + 1) }
    print("outer \(value) ends")
}
let inner = loop.sink { print("inner \($0)") }
loop.send(1)

print("# current value")
let current = CurrentValueSubject<Int, Never>(10)
let reader = current.sink { print("received \($0), stored \(current.value)") }
current.send(11)
current.value = 12

print("# @Published")
let settings = Settings()
let changes = settings.objectWillChange.sink { print("will change, volume is \(settings.volume)") }
let volume = settings.$volume.sink { print("volume \($0), property is \(settings.volume)") }
settings.volume = 2
settings.volume = 2
settings.name = "b"
let distinct = settings.$volume.removeDuplicates().dropFirst().sink { print("distinct \($0)") }
settings.volume = 2
settings.volume = 3

print("# joining")
let left = PassthroughSubject<Int, Never>(), right = PassthroughSubject<String, Never>()
let latest = watch("latest", left.combineLatest(right).map { "\($0)\($1)" })
let zipped = watch("zip", left.zip(right).map { "\($0)\($1)" })
let merged = watch("merge", left.map(String.init).merge(with: right))
left.send(1); left.send(2); right.send("a"); right.send("b"); left.send(3)
left.send(completion: .finished)
right.send("c")
right.send(completion: .finished)

print("# errors")
struct Broken: Error {}
let failing = watch("caught", [1, 2, 3].publisher.tryMap { if $0 == 2 { throw Broken() }; return $0 }
    .catch { _ in Just(99) })
let events = [1, 2].publisher.handleEvents(
    receiveSubscription: { _ in print("subscription") }, receiveOutput: { print("output \($0)") },
    receiveCompletion: { print("completion \($0)") }, receiveCancel: { print("cancel") },
    receiveRequest: { print("request \($0)") }).prefix(1).sink { print("got \($0)") }

print("# main queue")
let queued = PassthroughSubject<Int, Never>()
let delivery = queued.receive(on: DispatchQueue.main).sink { print("delivered \($0)") }
queued.send(1)
print("after send")
try? await Task.sleep(for: .seconds(0.2))
queued.send(2)
delivery.cancel()
try? await Task.sleep(for: .seconds(0.2))
print("end")
