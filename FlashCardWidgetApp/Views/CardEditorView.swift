import PhotosUI
import SwiftUI
import UIKit

struct CardEditorView: View {
    @EnvironmentObject private var store: FlashCardStore
    @Environment(\.dismiss) private var dismiss

    let deckID: UUID
    let existingCard: FlashCard?

    @State private var japaneseWord: String
    @State private var reading: String
    @State private var vietnameseMeaning: String
    @State private var wordType: WordType
    @State private var exampleJapanese: String
    @State private var exampleVietnamese: String
    @State private var isMastered: Bool

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var newImageData: Data?
    @State private var removeExistingImage = false

    init(deckID: UUID, existingCard: FlashCard?) {
        self.deckID = deckID
        self.existingCard = existingCard
        _japaneseWord = State(initialValue: existingCard?.japaneseWord ?? "")
        _reading = State(initialValue: existingCard?.reading ?? "")
        _vietnameseMeaning = State(initialValue: existingCard?.vietnameseMeaning ?? "")
        _wordType = State(initialValue: existingCard?.wordType ?? .noun)
        _exampleJapanese = State(initialValue: existingCard?.exampleJapanese ?? "")
        _exampleVietnamese = State(initialValue: existingCard?.exampleVietnamese ?? "")
        _isMastered = State(initialValue: existingCard?.isMastered ?? false)
    }

    private var previewImage: UIImage? {
        if let newImageData, let img = UIImage(data: newImageData) {
            return img
        }
        if !removeExistingImage {
            return FlashCardPersistence.loadCardImage(fileName: existingCard?.imageFileName)
        }
        return nil
    }

    private var canSave: Bool {
        !japaneseWord.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !vietnameseMeaning.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Từ vựng tiếng Nhật") {
                    TextField("Từ tiếng Nhật (VD: 桜, 食べる)", text: $japaneseWord)
                    TextField("Cách đọc Hiragana / Katakana (VD: さくら)", text: $reading)
                    Picker("Từ loại", selection: $wordType) {
                        ForEach(WordType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    TextField("Nghĩa tiếng Việt (VD: Hoa anh đào)", text: $vietnameseMeaning)
                }

                Section("Ảnh minh họa") {
                    HStack(spacing: 14) {
                        if let previewImage {
                            Image(uiImage: previewImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 84, height: 84)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(wordType.badgeColor.opacity(0.15))
                                Image(systemName: "photo.badge.plus")
                                    .font(.title2)
                                    .foregroundStyle(wordType.badgeColor)
                            }
                            .frame(width: 84, height: 84)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                Label(
                                    previewImage == nil ? "Chọn ảnh từ thư viện" : "Đổi ảnh khác",
                                    systemImage: "photo.on.rectangle"
                                )
                            }

                            if previewImage != nil {
                                Button(role: .destructive) {
                                    selectedPhotoItem = nil
                                    newImageData = nil
                                    removeExistingImage = true
                                } label: {
                                    Label("Xoá ảnh minh họa", systemImage: "trash")
                                        .font(.caption)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Câu ví dụ") {
                    TextField("Câu ví dụ tiếng Nhật", text: $exampleJapanese, axis: .vertical)
                        .lineLimit(2...4)
                    TextField("Nghĩa tiếng Việt của câu ví dụ", text: $exampleVietnamese, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section {
                    Toggle("Đã thuộc từ này", isOn: $isMastered)
                }
            }
            .navigationTitle(existingCard == nil ? "Thêm thẻ mới" : "Chỉnh sửa thẻ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        saveCard()
                    }
                    .disabled(!canSave)
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self) {
                        newImageData = data
                        removeExistingImage = false
                    }
                }
            }
        }
    }

    private func saveCard() {
        let card = FlashCard(
            id: existingCard?.id ?? UUID(),
            japaneseWord: japaneseWord.trimmingCharacters(in: .whitespacesAndNewlines),
            reading: reading.trimmingCharacters(in: .whitespacesAndNewlines),
            vietnameseMeaning: vietnameseMeaning.trimmingCharacters(in: .whitespacesAndNewlines),
            wordType: wordType,
            exampleJapanese: exampleJapanese.trimmingCharacters(in: .whitespacesAndNewlines),
            exampleVietnamese: exampleVietnamese.trimmingCharacters(in: .whitespacesAndNewlines),
            imageFileName: existingCard?.imageFileName,
            symbolFallback: existingCard?.symbolFallback,
            isMastered: isMastered,
            createdAt: existingCard?.createdAt ?? Date()
        )

        store.upsertCard(
            card,
            in: deckID,
            newImageData: newImageData,
            removeExistingImage: removeExistingImage
        )
        dismiss()
    }
}
