import SwiftUI

struct Box: View {
    let name: String
    init(_ name: String) { self.name = name }
    var body: some View { Color.gray.accessibilityElement().accessibilityLabel(name) }
}

struct StackFlex: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 0) {
                Box("a flexible")
                Box("a fixed 50").frame(width: 50)
                Box("a flexible 2")
            }.frame(width: 300, height: 20)
            HStack(spacing: 0) {
                Box("b max 100").frame(maxWidth: 100)
                Box("b min 100").frame(minWidth: 100)
            }.frame(width: 150, height: 20)
            HStack(spacing: 0) {
                Box("c max 100").frame(maxWidth: 100)
                Box("c 90 to 200").frame(minWidth: 90, maxWidth: 200)
            }.frame(width: 150, height: 20)
            HStack(spacing: 0) {
                Box("d min 80").frame(minWidth: 80)
                Box("d min 90").frame(minWidth: 90)
            }.frame(width: 100, height: 20)
            HStack {
                Box("e default spacing")
                Box("e default spacing 2")
            }.frame(width: 200, height: 20)
            HStack(spacing: 0) {
                Box("f before spacer").frame(width: 30)
                Spacer()
                Box("f after spacer").frame(width: 30)
            }.frame(width: 200, height: 20)
            HStack(spacing: 0) {
                Box("g max 40").frame(maxWidth: 40)
                Box("g max 60").frame(maxWidth: 60)
            }.frame(width: 200, height: 20)
            HStack(alignment: .bottom, spacing: 5) {
                Box("h tall").frame(width: 20, height: 40)
                Box("h short").frame(width: 20, height: 10)
            }
        }
    }
}
