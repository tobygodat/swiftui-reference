import SwiftUI

final class Edition: ObservableObject {
    @Published private(set) var prints = 0
    func add() { prints += 1 }
    func clear() { prints = 0 }
}

struct PrintDesk {
    @StateObject var edition = Edition()
}

extension PrintDesk: View {
    var body: some View {
        ZStack {
            Color.mint
            VStack(spacing: 18) {
                Text("Edition 07").font(.headline).foregroundStyle(.green)
                Text("\(edition.prints) prints").font(.largeTitle).bold()
                HStack(spacing: 12) {
                    Button(action: edition.add) {
                        Label("Add", systemImage: "plus")
                            .padding(12)
                            .background(.green, in: RoundedRectangle(cornerRadius: 12))
                            .foregroundStyle(.white)
                    }
                    Button(action: edition.clear) {
                        Label("Clear", systemImage: "trash")
                            .padding(12)
                            .background(.mint, in: RoundedRectangle(cornerRadius: 12))
                            .foregroundStyle(.green)
                    }
                }
            }
            .padding(24)
            .background(.white)
            .border(.green, width: 2)
            .frame(maxWidth: .infinity, maxHeight: 240)
        }
    }
}

@main struct Studio: App {
    var body: some Scene { WindowGroup { PrintDesk() } }
}
