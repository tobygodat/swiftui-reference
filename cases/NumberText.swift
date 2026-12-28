import SwiftUI

enum Size: String { case small }
struct Pair { var left = 1; var right = 2.5 }
struct Named: CustomStringConvertible { var description: String { "named 1234.5" } }

/// How values in string literals look in texts and titles, against the same values in a String.
struct NumberText: View {
    @State private var on = false
    @State private var note = ""
    private let whole = 1234567, negative = -98765, small: Int8 = -12, short: Int32 = 12345, unsigned: UInt = 54321, byte: UInt8 = 200
    private let half = 0.5, large = 1234567.891, third = 1.0 / 3, tiny = 0.0000004, float: Float = 2.25, width: CGFloat = 1024.5
    private let maybe: Int? = 1500, none: Int? = nil, maybeHalf: Double? = 0.25
    private let list = [1000, 2000], range = 1...1500, decimal = Decimal(string: "1234.5")!, letter: Character = "x", part: Substring = "part"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    Group {
                        Text("whole \(whole) \(negative)")
                        Text("sizes \(small) \(short) \(unsigned) \(byte)")
                        Text("half \(half) \(-half)")
                        Text("large \(large)")
                        Text("third \(third) \(tiny)")
                        Text("float \(float) \(width)")
                        Text("odd \(Double.infinity) \(Double.nan)")
                    }
                    Group {
                        Text("maybe \(maybe as Any)")
                        Text("maybe \(String(describing: maybe)) \(String(describing: none)) \(String(describing: maybeHalf))")
                        Text("list \(String(describing: list)) \(String(describing: range))")
                        Text("decimal \(String(describing: decimal)) \(String(letter)) \(String(part))")
                        Text("kinds \(String(describing: Size.small)) \(String(describing: Pair())) \(String(describing: Named()))")
                        Text("percent 100% \(whole)%")
                        Text("specified \(half, specifier: "%.2f") \(whole, specifier: "%05d")")
                        Text("style \(whole, format: .number) \(half, format: .percent)")
                    }
                    Group {
                        Text(verbatim: "verbatim \(whole) \(half)")
                        Text("string \(whole) \(half)" as String)
                        Text("\(whole)")
                        Text("\(half)")
                        Text("in a string \("\(whole) \(half)")")
                    }
                    Group {
                        Button("button \(whole) \(half)") {}
                        Toggle("toggle \(whole)", isOn: $on)
                        TextField("field \(whole)", text: $note)
                        Label("label \(whole)", systemImage: "star")
                        ProgressView("progress \(whole)", value: 0.5)
                        NavigationLink("link \(whole)") { Text("next") }
                        Text("a").accessibilityLabel("spoken \(whole)")
                    }
                    Section("section \(whole)") { Text("inside") }
                }
            }
            .navigationTitle("title \(whole)")
        }
    }
}
