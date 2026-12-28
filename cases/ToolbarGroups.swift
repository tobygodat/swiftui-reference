import SwiftUI

/// Where groups of toolbar items go by placement, in a page and in a sheet.
struct ToolbarGroups: View {
    @State private var page = 0
    @State private var sheet = false
    var body: some View {
        NavigationStack {
            VStack { Button("Next") { page += 1 }; Button("Sheet") { sheet = true }; Text("Page \(page)") }
                .navigationTitle("Title").navigationBarTitleDisplayMode(.inline)
                .toolbar { items(page) }
        }
        .sheet(isPresented: $sheet) {
            NavigationStack {
                Text("In sheet").navigationTitle("Sheet title").navigationBarTitleDisplayMode(.inline).toolbar {
                    ToolbarItemGroup(placement: .cancellationAction) { Button("Cancel") { sheet = false }; Button("Help") {} }
                    ToolbarItemGroup(placement: .confirmationAction) { Button("Draft") {}; Button("Send") { sheet = false } }
                }
            }
        }
    }

    @ToolbarContentBuilder private func items(_ page: Int) -> some ToolbarContent {
        switch page {
        case 0: ToolbarItemGroup(placement: .navigationBarTrailing) { Button("One") {}; Button("Two") {} }
        case 1:
            ToolbarItem(placement: .navigationBarLeading) { Button("Left") {} }
            ToolbarItem(placement: .navigationBarTrailing) { Button("Right") {} }
        case 2: ToolbarItem(placement: .topBarTrailing) { Button("Bare") {} }.sharedBackgroundVisibility(.hidden)
        case 3: ToolbarItemGroup(placement: .bottomBar) { Button("Low") {}; Spacer(); Button("Lower") {} }
        default:
            ToolbarItem(placement: .principal) { Text("Middle") }
            ToolbarItem(placement: .primaryAction) { Button("First") {} }
            ToolbarItem(placement: .secondaryAction) { Button("Second") {} }
        }
    }
}
