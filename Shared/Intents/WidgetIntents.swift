import AppIntents
import Foundation
import WidgetKit

struct FlipCardIntent: AppIntent {
    static var title: LocalizedStringResource = "Lật thẻ Flashcard"
    static var description = IntentDescription("Chuyển đổi giữa mặt từ vựng và mặt nghĩa + ví dụ.")

    func perform() async throws -> some IntentResult {
        FlashCardPersistence.toggleFlip()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct NextCardIntent: AppIntent {
    static var title: LocalizedStringResource = "Thẻ tiếp theo"
    static var description = IntentDescription("Chuyển sang thẻ flashcard tiếp theo trên Widget.")

    func perform() async throws -> some IntentResult {
        FlashCardPersistence.moveCard(step: 1)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct PreviousCardIntent: AppIntent {
    static var title: LocalizedStringResource = "Thẻ trước"
    static var description = IntentDescription("Quay lại thẻ flashcard trước đó trên Widget.")

    func perform() async throws -> some IntentResult {
        FlashCardPersistence.moveCard(step: -1)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct ToggleMasteredIntent: AppIntent {
    static var title: LocalizedStringResource = "Đánh dấu đã thuộc"
    static var description = IntentDescription("Đánh dấu hoặc bỏ đánh dấu đã thuộc cho thẻ hiện tại.")

    func perform() async throws -> some IntentResult {
        FlashCardPersistence.toggleCurrentCardMastered()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
