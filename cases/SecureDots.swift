import SwiftUI

/// Where a secure field draws its dots, how large they are and how far apart.
struct SecureDots: View {
    @State private var word = "abcd"
    var body: some View {
        VStack(spacing: 40) {
            SecureField("Body", text: $word).frame(width: 100)
            SecureField("Large", text: $word).font(.system(size: 34)).frame(width: 200)
        }
        .foregroundStyle(Color(red: 0, green: 0, blue: 0))
    }
}
