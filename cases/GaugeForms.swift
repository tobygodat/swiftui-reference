import SwiftUI

/// Frames and names of gauges in each style, with and without labels, and what a style of the app's own is given.
struct GaugeForms: View {
    @State private var page = 0

    struct Told: GaugeStyle {
        func makeBody(configuration: Configuration) -> some View {
            VStack(spacing: 0) {
                configuration.label
                Text(verbatim: "value \(configuration.value)")
                if configuration.currentValueLabel != nil { Text("has current") }
                if configuration.minimumValueLabel != nil { Text("has least") }
                if configuration.maximumValueLabel != nil { Text("has most") }
            }
        }
    }

    @ViewBuilder private var gauges: some View {
        Gauge(value: 0.25) { Text("Plain") }
        Gauge(value: 30, in: 0...40) { Text("Now") } currentValueLabel: { Text("30") }
        Gauge(value: 5, in: 0...10) { Text("All") } currentValueLabel: { Text("5") } minimumValueLabel: { Text("0") } maximumValueLabel: { Text("10") }
        Gauge(value: 0.5) { EmptyView() }
    }

    var body: some View {
        VStack(spacing: 20) {
            Button("Next") { page += 1 }
            switch page {
            case 0: gauges
            case 1: gauges.gaugeStyle(.linearCapacity)
            case 2: gauges.gaugeStyle(.accessoryLinear)
            case 3: gauges.gaugeStyle(.accessoryLinearCapacity)
            case 4: gauges.gaugeStyle(.accessoryCircular)
            case 5: gauges.gaugeStyle(.accessoryCircularCapacity)
            case 6:
                Gauge(value: 50, in: 0...40) { Text("Over") }.gaugeStyle(Told())
                Gauge(value: -5, in: 0...40) { Text("Under") }.gaugeStyle(Told())
                Gauge(value: 5, in: 0...10) { Text("All") } currentValueLabel: { Text("5") } minimumValueLabel: { Text("0") } maximumValueLabel: { Text("10") }.gaugeStyle(Told())
            default:
                gauges.tint(.red)
                Gauge(value: 0.5) { Text("Shaded") }.gaugeStyle(.accessoryCircular).tint(Gradient(colors: [.green, .red]))
            }
        }
        .padding(.horizontal, 20)
    }
}
