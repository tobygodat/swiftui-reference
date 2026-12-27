import Charts
import SwiftUI

struct Sale: Identifiable {
    let day: String, amount: Int
    var id: String { day }
}

struct ChartMarks: View {
    @State private var sales = [Sale(day: "Mon", amount: 3), Sale(day: "Tue", amount: 8), Sale(day: "Wed", amount: 5)]
    @State private var lines = false

    var body: some View {
        VStack {
            Button("Add Thu") { sales.append(Sale(day: "Thu", amount: 16)) }
            Button("Lines") { lines = true }
            Chart(sales) { sale in
                if lines {
                    LineMark(x: .value("Day", sale.day), y: .value("Amount", sale.amount))
                } else {
                    BarMark(x: .value("Day", sale.day), y: .value("Amount", sale.amount))
                }
            }
            .frame(width: 300, height: 200)
        }
    }
}
