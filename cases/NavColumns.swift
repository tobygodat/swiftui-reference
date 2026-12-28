import SwiftUI

struct NavColumns: View {
    var body: some View {
        NavigationView {
            VStack { Text("Left"); NavigationLink("Open", destination: Text("Opened")) }
                .navigationBarTitle("First", displayMode: .inline)
                .onAppear { print("appear left") }
            Text("Right")
                .navigationBarTitle("Second", displayMode: .inline)
                .onAppear { print("appear right") }
        }
    }
}
