import SwiftUI

final class Store: ObservableObject {
    @Published var name = "store"
    @Published var isOn = false
    @Published var user = User()
}
struct User { var first = "Ann"; var tags = ["a", "b"]; var address = Address() }
struct Address { var city = "Oslo" }
@Observable final class Model { var name = "model"; var user = User() }

struct Changer: View {
    let name: String
    @Binding var text: String
    var body: some View {
        let _ = print("\(name) body")
        HStack { Button("Change \(name)") { text += "+" }; Text("\(name) \(text)") }
    }
}
struct ByObserved: View { @ObservedObject var store: Store; var body: some View { Changer(name: "observed", text: $store.user.first) } }
struct ByEnvironment: View { @EnvironmentObject var store: Store; var body: some View { Changer(name: "environment", text: $store.user.address.city) } }
struct ByBindable: View { @Bindable var model: Model; var body: some View { Changer(name: "bindable", text: $model.user.first) } }
struct ByBinding: View { @Binding var user: User; var body: some View { Changer(name: "binding", text: $user.address.city) } }

/// A binding to a member, made from each property wrapper, also through several members and an index.
struct MemberBindings: View {
    @StateObject private var store = Store()
    @State private var user = User()
    @State private var model = Model()
    var body: some View {
        VStack {
            Changer(name: "state object", text: $store.name)
            Toggle("On", isOn: $store.isOn)
            Text("isOn \(store.isOn)")
            ByObserved(store: store)
            ByEnvironment().environmentObject(store)
            Changer(name: "state", text: $user.first)
            Changer(name: "index", text: $user.tags[1])
            ByBinding(user: $user)
            ByBindable(model: model)
            Text("all \(store.name) \(store.user.first) \(store.user.address.city) \(user.first) \(user.tags.joined()) \(user.address.city) \(model.user.first)")
        }
    }
}
