import SwiftUI

/// The same numbers in an app whose own locale is German, and nothing set in the environment.
@main struct NumberDevice: App {
    init() { UserDefaults.standard.set("de_DE", forKey: "AppleLocale") }
    var body: some Scene { WindowGroup { Numbers() } }
}

struct Numbers: View {
    @Environment(\.locale) private var locale
    @State private var page = 0
    private let whole = 1234567, negative = -98765, small = 42, half = 0.5, large = 1234567.891, float: Float = 2.25, width: CGFloat = 1024.5
    private let decimal = Decimal(string: "1234567.891")!

    private var title: Text {
        switch page {
        case 0: Text("price \(1234.50, format: .currency(code: "EUR"))")
        case 1: Text("fixed \(1234.5, specifier: "%.2f")")
        default: Text("title \(whole) \(half)")
        }
    }
    @ViewBuilder private var plain: some View {
        Text("whole \(whole) \(negative)")
        Text("half \(half) \(-half)")
        Text("large \(large)")
        Text("float \(float) \(width)")
        Text("odd \(Double.infinity) \(Double.nan)")
        Text("percent \(whole)%")
        Text(verbatim: "verbatim \(whole) \(half)")
        Text("string \(whole) \(half)" as String)
        Text("printed \(String(format: "%.2f %d", large, whole))")
        Text("formatted \(large.formatted()) \(whole.formatted())")
        Button("button \(whole) \(half)") {}
        Toggle("toggle \(whole)", isOn: .constant(true))
        Label("label \(whole)", systemImage: "star")
        Text("a").accessibilityLabel("spoken \(large)")
    }
    @ViewBuilder private var specified: some View {
        Text("places \(half, specifier: "%.2f") \(large, specifier: "%.1f") \(large, specifier: "%.0f")")
        Text("double \(large, specifier: "%f") \(large, specifier: "%g") \(large, specifier: "%e")")
        Text("wide \(half, specifier: "%8.2f") \(large, specifier: "%012.1f") \(half, specifier: "%+.1f")")
        Text("grouped \(large, specifier: "%'.2f") \(whole, specifier: "%'d")")
        Text("whole \(whole, specifier: "%d") \(whole, specifier: "%lld") \(small, specifier: "%05d")")
        Text("signed \(small, specifier: "%+d") \(small, specifier: "%4d") \(small, specifier: "%x")")
        Text("small float \(float, specifier: "%.1f") \(width, specifier: "%.1f")")
    }
    @ViewBuilder private var formatted: some View {
        Text("price \(1234.50, format: .currency(code: "EUR"))")
        Text("fixed \(1234.5, specifier: "%.2f")")
        Text("number \(whole, format: .number) \(large, format: .number)")
        Text("fraction \(large, format: .number.precision(.fractionLength(2))) \(half, format: .number.precision(.fractionLength(0...1)))")
        Text("no groups \(whole, format: .number.grouping(.never))")
        Text("percent \(half, format: .percent) \(small, format: .percent)")
        Text("euro \(large, format: .currency(code: "EUR")) dollar \(large, format: .currency(code: "USD"))")
        Text("short \(whole, format: .number.notation(.compactName)) \(large, format: .number.notation(.scientific))")
        Text("signed \(whole, format: .number.sign(strategy: .always()))")
        Text("decimal \(decimal, format: .number)")
        Text(whole, format: .number)
        Text(large, format: .number.precision(.fractionLength(1)))
        Text("own locale \(large, format: .number.locale(Locale(identifier: "en_US")))")
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 2) {
                Button("Next") { page += 1 }
                Text(verbatim: "environment \(locale.identifier) current \(Locale.current.identifier)")
                switch page {
                case 0: plain
                case 1: specified
                default: formatted
                }
            }
            .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
        }
    }
}
