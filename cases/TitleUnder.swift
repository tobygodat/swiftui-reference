import SwiftUI

/// Where the first row stands under a large title when the list, or the stack around it, ignores the safe area.
struct TitleUnder: View {
    @State private var page = 0

    var list: some View { List { Text("Row 1"); Text("Row 2") } }
    var bar: some View { Text("Bar").frame(height: 100) }

    var body: some View {
        Group {
            switch page {
            case 0:
                NavigationView {
                    VStack { list; Spacer(); bar }.edgesIgnoringSafeArea(.all).navigationBarTitle(Text("Title"))
                }
            case 1:
                NavigationView {
                    VStack { list; Spacer(); bar }.edgesIgnoringSafeArea(.bottom).navigationBarTitle(Text("Title"))
                }
            case 2:
                NavigationStack { list.ignoresSafeArea().navigationTitle("Title") }
            case 3:
                NavigationView {
                    VStack {
                        ScrollView { Text("Row 1"); Text("Row 2") }
                        Spacer()
                        bar
                    }
                    .edgesIgnoringSafeArea(.all).navigationBarTitle(Text("Title"))
                }
            default:
                NavigationView {
                    VStack { list; Spacer(); bar }.navigationBarTitle(Text("Title"))
                }
            }
        }
        .overlay { Button("Next") { page += 1 } }
    }
}
