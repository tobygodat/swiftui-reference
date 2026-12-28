import SwiftUI

/// What date pickers and a wheel do under a finger. Needs real touches.
struct DateFingers: View {
    @State private var date = Date(timeIntervalSince1970: 1_790_000_000)  // 2026-09-21 14:13:20 UTC
    @State private var row = 5
    @State private var page = 0

    var body: some View {
        VStack(spacing: 20) {
            Text("Dates")
            Button("Next") { page += 1 }
            switch page {
            case 0: DatePicker("Day", selection: $date, displayedComponents: .date)
            case 1: DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute)
            case 2: DatePicker("Graphical", selection: $date, displayedComponents: .date).datePickerStyle(.graphical)
            default:
                Picker("Row", selection: $row) { ForEach(0..<20) { Text("Row \($0)") } }.pickerStyle(.wheel)
                    .background(Color.yellow.accessibilityElement().accessibilityLabel("Wheel"))
            }
        }
        .padding()
        .onChange(of: date) { print("date \(Int($0.timeIntervalSince1970)) to \(Int($1.timeIntervalSince1970))") }
        .onChange(of: row) { print("row \($0) to \($1)") }
    }
}
