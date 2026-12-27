import SwiftUI
import Observation

struct Item: Identifiable, Equatable { let id: String; var done = false }
struct Form1: Equatable { var name = ""; var flag = false; var items = [Item(id: "a"), Item(id: "b")]; var note: String? }

@Observable @MainActor final class Model { var on = false; var form = Form1() }

struct Editor: View {
    @Binding var form: Form1
    init(form: Binding<Form1>) { _form = form }
    var body: some View {
        Toggle("Flag", isOn: $form.flag)
        TextField("Name", text: $form.name)
        ForEach($form.items) { $item in Toggle("\(item.id) done", isOn: $item.done) }
        Toggle("Second", isOn: $form.items[1].done)
        if let note = Binding($form.note) { Text("Note \(note.wrappedValue)") }
        Button("Has note") { form.note = "hi" }
        Button("Clear note") { form.note = nil }
    }
}

struct ModelEditor: View {
    @Bindable var model: Model
    var body: some View { Toggle("Model on", isOn: $model.on) }
}

struct BindingForms: View {
    @State private var form = Form1()
    @State private var model = Model()
    var body: some View {
        VStack {
            Text("\(form.name) \(form.flag) \(form.items.map { "\($0.id)\($0.done)" }.joined(separator: ",")) \(form.note ?? "nil")")
            Text("Model \(model.on)")
            Editor(form: $form)
            ModelEditor(model: model)
        }
    }
}
