import SwiftUI

private let samples = [
    "Crème brûlée für Zoë", "Příliš žluťoučký kůň", "Łódź, Kraków, Gdańsk", "Günaydın, İstanbul", "Tiếng Việt rất đẹp",
    "Καλημέρα κόσμε", "Доброе утро, мир", "Party 🎉", "🎉🎂🥳", "👩‍👩‍👧 Family", "Flags 🇫🇷 🇯🇵", "❤️ Likes", "★ 4.8 (212)", "✓ Done",
    "早上好，世界", "你好 World", "東京タワーへようこそ", "안녕하세요 여러분", "صباح الخير", "שלום עולם", "नमस्ते दुनिया", "สวัสดีตอนเช้า",
    "“Quoted” – and — more…", "Ⓐ ½ × 3 ≈ 1.5", "A → B • C",
]

struct Block: View {
    let text: String
    let width: CGFloat
    var body: some View { Text(text).frame(width: width, alignment: .leading) }
}

/// Text that a Latin font lacks. Only the size of each whole string is recorded.
struct TextScripts: View {
    @State private var page = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button("Next page") { page += 1 }
            switch page {
            case 0: list(.body)
            case 1: list(.headline)
            case 2: list(.caption)
            case 3: list(.system(size: 24))
            default:
                Block(text: "今日は天気がいいので、公園まで歩いて行きましょう。", width: 150)
                Block(text: "我们今天下午三点在图书馆门口见面，请不要迟到。", width: 200)
                Block(text: "오늘은 날씨가 좋아서 공원까지 걸어갔습니다", width: 160)
                Block(text: "سنلتقي غدًا في المكتبة عند الساعة الثالثة", width: 150)
                Block(text: "พรุ่งนี้เราจะไปตลาดด้วยกันตอนเช้า", width: 120)
                Block(text: "Great job 🎉🎉 you finished 🏁 the whole course 🥳", width: 170)
                Block(text: "Завтра утром мы поедем на озеро", width: 140)
            }
        }
    }

    func list(_ font: Font) -> some View {
        ForEach(samples, id: \.self) { Text($0).font(font).fixedSize() }
    }
}
