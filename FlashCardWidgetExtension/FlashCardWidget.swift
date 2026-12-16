import SwiftUI
import WidgetKit

struct FlashCardTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> FlashCardEntry {
        let sample = FlashCardLibrary.sampleLibrary().decks[0].cards[0]
        return FlashCardEntry(
            date: Date(),
            deckName: "Tiếng Nhật N5 cơ bản",
            card: sample,
            cardIndex: 0,
            totalCards: 5,
            isFlipped: false,
            showMeaningOnFront: false,
            cardImage: nil
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (FlashCardEntry) -> Void) {
        completion(loadCurrentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FlashCardEntry>) -> Void) {
        let entry = loadCurrentEntry()
        // Refresh gently every 2 hours or immediately when user taps widget buttons / edits in app
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 2, to: Date()) ?? Date().addingTimeInterval(7200)
        let timeline = Timeline(entries: [entry], policy: .after(nextRefresh))
        completion(timeline)
    }

    private func loadCurrentEntry() -> FlashCardEntry {
        let library = FlashCardPersistence.loadLibrary()
        let resolved = FlashCardPersistence.currentWidgetCard(in: library)
        let image = FlashCardPersistence.loadCardImage(fileName: resolved.card?.imageFileName)

        return FlashCardEntry(
            date: Date(),
            deckName: resolved.deckName,
            card: resolved.card,
            cardIndex: resolved.index,
            totalCards: resolved.total,
            isFlipped: library.widgetSettings.isFlipped,
            showMeaningOnFront: library.widgetSettings.showMeaningOnFront,
            cardImage: image
        )
    }
}

struct FlashCardWidget: Widget {
    let kind: String = "FlashCardJPWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: FlashCardTimelineProvider()) { entry in
            WidgetCardView(entry: entry)
        }
        .configurationDisplayName("FlashCard Tiếng Nhật")
        .description("Ôn từ vựng tiếng Nhật kèm nghĩa, từ loại, ảnh minh họa và câu ví dụ ngay trên màn hình chính.")
        .supportedFamilies([.systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}
