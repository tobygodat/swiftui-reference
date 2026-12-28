import SafariServices
import SwiftUI
import UIKit

struct Share: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIActivityViewController {
        print("make share")
        return UIActivityViewController(activityItems: ["Shared words"], applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) { print("update share") }
}

struct Safari: UIViewControllerRepresentable {
    final class Coordinator: NSObject, SFSafariViewControllerDelegate {
        func safariViewControllerDidFinish(_ controller: SFSafariViewController) { print("finished") }
    }
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let page = SFSafariViewController(url: URL(string: "https://example.com")!)
        page.delegate = context.coordinator
        return page
    }
    func updateUIViewController(_ controller: SFSafariViewController, context: Context) { print("update safari") }
}

struct SystemControllers: View {
    @State private var share = false
    @State private var safari = false
    var body: some View {
        VStack {
            Button("Share") { share = true }.sheet(isPresented: $share) { Share() }
            Button("Safari") { safari = true }.sheet(isPresented: $safari, onDismiss: { print("dismissed") }) { Safari() }
            Text("share \(share ? "on" : "off")")
        }
    }
}
