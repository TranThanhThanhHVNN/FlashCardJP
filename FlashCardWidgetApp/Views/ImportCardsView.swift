import SwiftUI

struct ImportCardsView: View {
    @EnvironmentObject private var store: FlashCardStore
    @Environment(\.dismiss) private var dismiss

    let deckID: UUID

    @State private var rawText = """
    図書館 | としょかん | Thư viện | Danh từ | 毎日図書館で勉強します。 | Mỗi ngày tôi đều học ở thư viện.
    飲む | のむ | Uống | Động từ 1 | 朝、コーヒーを飲みます。 | Buổi sáng tôi uống cà phê.
    """

    private var parsedCards: [FlashCard] {
        parseLines(rawText)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Định dạng mỗi dòng") {
                    Text("Từ Nhật | Cách đọc | Nghĩa Việt | Từ loại | Ví dụ JP | Nghĩa ví dụ")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                    Text("Có thể bỏ qua các cột phía sau nếu chưa có (tối thiểu: Từ Nhật | Nghĩa Việt).")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Dán danh sách từ") {
                    TextEditor(text: $rawText)
                        .frame(minHeight: 160)
                        .font(.subheadline)
                }

                Section("Xem trước (\(parsedCards.count) thẻ hợp lệ)") {
                    ForEach(parsedCards) { card in
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(card.japaneseWord)
                                    .font(.headline)
                                if !card.displayReading.isEmpty {
                                    Text("(\(card.displayReading))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(card.wordType.shortLabel)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(card.wordType.badgeColor)
                            }
                            Text(card.vietnameseMeaning)
                                .font(.subheadline)
                            if !card.exampleJapanese.isEmpty {
                                Text(card.exampleJapanese)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Import nhanh")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Thêm \(parsedCards.count) thẻ") {
                        store.importCards(parsedCards, into: deckID)
                        dismiss()
                    }
                    .disabled(parsedCards.isEmpty)
                }
            }
        }
    }

    private func parseLines(_ text: String) -> [FlashCard] {
        text
            .components(separatedBy: .newlines)
            .compactMap { line -> FlashCard? in
                let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { return nil }

                let separator: Character = trimmed.contains("|") ? "|" : (trimmed.contains("\t") ? "\t" : ",")
                let parts = trimmed
                    .split(separator: separator, omittingEmptySubsequences: false)
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }

                guard parts.count >= 2 else { return nil }

                let word = parts[0]
                guard !word.isEmpty else { return nil }

                if parts.count == 2 {
                    return FlashCard(
                        japaneseWord: word,
                        vietnameseMeaning: parts[1]
                    )
                }

                let reading = parts[1]
                let meaning = parts[2]
                guard !meaning.isEmpty else { return nil }

                let wordType = parts.count > 3 ? mapWordType(parts[3]) : .noun
                let exJP = parts.count > 4 ? parts[4] : ""
                let exVN = parts.count > 5 ? parts[5] : ""

                return FlashCard(
                    japaneseWord: word,
                    reading: reading,
                    vietnameseMeaning: meaning,
                    wordType: wordType,
                    exampleJapanese: exJP,
                    exampleVietnamese: exVN
                )
            }
    }

    private func mapWordType(_ raw: String) -> WordType {
        let lower = raw.lowercased()
        if lower.contains("nhóm 1") || lower.contains("động từ 1") || lower.contains("v1") {
            return .verb1
        }
        if lower.contains("nhóm 2") || lower.contains("động từ 2") || lower.contains("v2") {
            return .verb2
        }
        if lower.contains("nhóm 3") || lower.contains("động từ 3") || lower.contains("v3") {
            return .verb3
        }
        if lower.contains("い") || lower.contains("adj-i") {
            return .iAdjective
        }
        if lower.contains("な") || lower.contains("adj-na") {
            return .naAdjective
        }
        if lower.contains("phó") || lower.contains("adv") {
            return .adverb
        }
        if lower.contains("trợ") || lower.contains("particle") {
            return .particle
        }
        if lower.contains("cụm") || lower.contains("mẫu") {
            return .expression
        }
        if lower.contains("danh") || lower.contains("noun") {
            return .noun
        }
        return .other
    }
}
