import Foundation
import SwiftUI

enum WordType: String, Codable, CaseIterable, Identifiable, Hashable {
    case noun = "Danh từ"
    case verb1 = "Động từ (Nhóm 1)"
    case verb2 = "Động từ (Nhóm 2)"
    case verb3 = "Động từ (Nhóm 3)"
    case iAdjective = "Tính từ -い"
    case naAdjective = "Tính từ -な"
    case adverb = "Phó từ"
    case particle = "Trợ từ"
    case expression = "Cụm từ"
    case other = "Khác"

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .noun: return "Danh từ"
        case .verb1: return "Động từ I"
        case .verb2: return "Động từ II"
        case .verb3: return "Động từ III"
        case .iAdjective: return "Tính từ -い"
        case .naAdjective: return "Tính từ -な"
        case .adverb: return "Phó từ"
        case .particle: return "Trợ từ"
        case .expression: return "Cụm từ"
        case .other: return "Khác"
        }
    }

    var badgeColor: Color {
        switch self {
        case .noun: return Color(red: 0.18, green: 0.49, blue: 0.90)
        case .verb1, .verb2, .verb3: return Color(red: 0.85, green: 0.30, blue: 0.32)
        case .iAdjective: return Color(red: 0.14, green: 0.63, blue: 0.48)
        case .naAdjective: return Color(red: 0.08, green: 0.58, blue: 0.64)
        case .adverb: return Color(red: 0.56, green: 0.36, blue: 0.84)
        case .particle: return Color(red: 0.86, green: 0.52, blue: 0.12)
        case .expression: return Color(red: 0.78, green: 0.28, blue: 0.58)
        case .other: return Color.gray
        }
    }
}

struct FlashCard: Identifiable, Codable, Hashable {
    var id: UUID
    var japaneseWord: String
    var reading: String
    var vietnameseMeaning: String
    var wordType: WordType
    var exampleJapanese: String
    var exampleVietnamese: String
    var imageFileName: String?
    var symbolFallback: String?
    var isMastered: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        japaneseWord: String,
        reading: String = "",
        vietnameseMeaning: String,
        wordType: WordType = .noun,
        exampleJapanese: String = "",
        exampleVietnamese: String = "",
        imageFileName: String? = nil,
        symbolFallback: String? = nil,
        isMastered: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.japaneseWord = japaneseWord
        self.reading = reading
        self.vietnameseMeaning = vietnameseMeaning
        self.wordType = wordType
        self.exampleJapanese = exampleJapanese
        self.exampleVietnamese = exampleVietnamese
        self.imageFileName = imageFileName
        self.symbolFallback = symbolFallback
        self.isMastered = isMastered
        self.createdAt = createdAt
    }

    var displayReading: String {
        let trimmedReading = reading.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedWord = japaneseWord.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedReading.isEmpty || trimmedReading == trimmedWord {
            return ""
        }
        return trimmedReading
    }
}

struct FlashCardDeck: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var description: String
    var cards: [FlashCard]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        description: String = "",
        cards: [FlashCard] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.cards = cards
        self.createdAt = createdAt
    }

    var masteredCount: Int {
        cards.filter(\.isMastered).count
    }
}

struct WidgetSettings: Codable, Equatable {
    var selectedDeckID: UUID?
    var currentCardID: UUID?
    var isFlipped: Bool
    var showMeaningOnFront: Bool
    var onlyUnmasteredInWidget: Bool

    init(
        selectedDeckID: UUID? = nil,
        currentCardID: UUID? = nil,
        isFlipped: Bool = false,
        showMeaningOnFront: Bool = false,
        onlyUnmasteredInWidget: Bool = false
    ) {
        self.selectedDeckID = selectedDeckID
        self.currentCardID = currentCardID
        self.isFlipped = isFlipped
        self.showMeaningOnFront = showMeaningOnFront
        self.onlyUnmasteredInWidget = onlyUnmasteredInWidget
    }
}

struct FlashCardLibrary: Codable {
    var decks: [FlashCardDeck]
    var widgetSettings: WidgetSettings

    static func sampleLibrary() -> FlashCardLibrary {
        let starterDeckID = UUID()
        let cards: [FlashCard] = [
            FlashCard(
                japaneseWord: "桜",
                reading: "さくら",
                vietnameseMeaning: "Hoa anh đào",
                wordType: .noun,
                exampleJapanese: "春になると、公園の桜がきれいに咲きます。",
                exampleVietnamese: "Khi mùa xuân đến, hoa anh đào trong công viên nở rất đẹp.",
                symbolFallback: "camera.macro"
            ),
            FlashCard(
                japaneseWord: "食べる",
                reading: "たべる",
                vietnameseMeaning: "Ăn",
                wordType: .verb2,
                exampleJapanese: "毎朝、七時に朝ごはんを食べます。",
                exampleVietnamese: "Mỗi sáng tôi ăn bữa sáng lúc 7 giờ.",
                symbolFallback: "fork.knife"
            ),
            FlashCard(
                japaneseWord: "静か",
                reading: "しずか",
                vietnameseMeaning: "Yên tĩnh, tĩnh lặng",
                wordType: .naAdjective,
                exampleJapanese: "この図書館はとても静かです。",
                exampleVietnamese: "Thư viện này rất yên tĩnh.",
                symbolFallback: "books.vertical.fill"
            ),
            FlashCard(
                japaneseWord: "新幹線",
                reading: "しんかんせん",
                vietnameseMeaning: "Tàu cao tốc Shinkansen",
                wordType: .noun,
                exampleJapanese: "新幹線で東京から大阪まで行きました。",
                exampleVietnamese: "Tôi đã đi từ Tokyo đến Osaka bằng tàu Shinkansen.",
                symbolFallback: "tram.fill"
            ),
            FlashCard(
                japaneseWord: "楽しい",
                reading: "たのしい",
                vietnameseMeaning: "Vui vẻ, thú vị",
                wordType: .iAdjective,
                exampleJapanese: "友達と日本語を勉強するのは楽しいです。",
                exampleVietnamese: "Học tiếng Nhật cùng bạn bè thật vui.",
                symbolFallback: "sparkles"
            )
        ]

        let deck = FlashCardDeck(
            id: starterDeckID,
            name: "Tiếng Nhật N5 cơ bản",
            description: "Bộ thẻ mẫu gồm từ vựng, từ loại, câu ví dụ và minh họa",
            cards: cards
        )

        return FlashCardLibrary(
            decks: [deck],
            widgetSettings: WidgetSettings(
                selectedDeckID: starterDeckID,
                currentCardID: cards.first?.id,
                isFlipped: false,
                showMeaningOnFront: false,
                onlyUnmasteredInWidget: false
            )
        )
    }
}
