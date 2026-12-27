import SwiftUI

@MainActor final class Parcel: ObservableObject {
    static var made = 0
    let ticket: Int
    @Published var address: String
    @Published private(set) var visits = [Int]()

    init(_ label: String) {
        Self.made += 1
        ticket = Self.made
        address = label
    }

    func scan() { visits.append(ticket) }
}

struct Desk: View {
    @StateObject private var parcel: Parcel
    @StateObject private var receipt = Parcel("receipt")
    var opened: Bool
    init(_ label: String, opened: Bool) {
        _parcel = StateObject(wrappedValue: Parcel(label))
        self.opened = opened
    }

    var body: some View {
        if opened {
            Text("\(parcel.ticket): \(parcel.address), \(parcel.visits.count) stops")
            Button("Scan", action: parcel.scan)
            Button("Mail") { receipt.scan() }
            Button("Rename") { parcel.address = "Dock" }
        }
        Text("Made \(Parcel.made)")
    }
}

struct Route: View {
    @State private var street = "Lake"
    @State private var opened = false
    @State private var replacement = false

    var body: some View {
        TextField("Street", text: $street)
        Button("Open") { opened.toggle() }
        Button("Swap") { replacement.toggle() }
        if replacement {
            Desk(street, opened: opened)
        } else {
            Desk(street, opened: opened)
        }
    }
}
