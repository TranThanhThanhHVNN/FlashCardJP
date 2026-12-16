import SwiftUI
import UIKit
import WidgetKit

struct WidgetSettingsView: View {
    @EnvironmentObject private var store: FlashCardStore
    @State private var previewFlipped = false
    @State private var showingResetAlert = false

    private var resolution: AppGroupResolution {
        FlashCardPersistence.resolution()
    }

    private var previewInfo: (deckName: String, card: FlashCard?, index: Int, total: Int) {
        FlashCardPersistence.currentWidgetCard(in: store.library)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Xem trước Widget ngang (Cỡ Trung bình)") {
                    widgetPreviewCard
                        .listRowInsets(EdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12))
                        .listRowBackground(Color.clear)
                }

                Section("Cấu hình hiển thị Widget") {
                    Picker("Bộ thẻ trên Widget", selection: Binding(
                        get: { store.widgetSettings.selectedDeckID ?? store.decks.first?.id },
                        set: { store.selectWidgetDeck($0) }
                    )) {
                        ForEach(store.decks) { deck in
                            Text("\(deck.name) (\(deck.cards.count))").tag(Optional(deck.id))
                        }
                    }

                    Toggle("Hiện nghĩa luôn ở mặt trước", isOn: Binding(
                        get: { store.widgetSettings.showMeaningOnFront },
                        set: { store.setShowMeaningOnFront($0) }
                    ))

                    Toggle("Chỉ hiện thẻ chưa thuộc", isOn: Binding(
                        get: { store.widgetSettings.onlyUnmasteredInWidget },
                        set: { store.setOnlyUnmasteredInWidget($0) }
                    ))

                    Button {
                        WidgetCenter.shared.reloadAllTimelines()
                    } label: {
                        Label("Làm mới Widget ngay", systemImage: "arrow.clockwise")
                    }
                }

                Section("Cách đưa Widget lên màn hình chính iPhone") {
                    Label("1. Nhấn giữ khoảng trống trên màn hình chính iPhone.", systemImage: "1.circle")
                    Label("2. Chạm nút + (hoặc Sửa -> Thêm tiện ích) ở góc trên.", systemImage: "2.circle")
                    Label("3. Tìm \"FlashCard Tiếng Nhật\" và chọn cỡ ngang (Trung bình).", systemImage: "3.circle")
                    Label("4. Trên Widget: chạm ảnh trái để đổi từ, chạm từ vựng để lật xem nghĩa & ví dụ, chạm nút ✓ để đánh dấu thuộc.", systemImage: "4.circle")
                }
                .font(.subheadline)

                Section("Trạng thái chia sẻ dữ liệu App Group") {
                    HStack {
                        Image(systemName: resolution.isUsingAppGroup ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(resolution.isUsingAppGroup ? .green : .orange)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(resolution.isUsingAppGroup ? "App Group đang hoạt động" : "Chưa nhận App Group")
                                .font(.subheadline.weight(.semibold))
                            Text("Group ID: \(resolution.groupID ?? "Không có") (\(resolution.source))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section {
                    Button(role: .destructive) {
                        showingResetAlert = true
                    } label: {
                        Label("Khôi phục bộ thẻ mẫu ban đầu", systemImage: "arrow.counterclockwise")
                    }
                }
            }
            .navigationTitle("Widget màn hình chính")
            .alert("Khôi phục bộ thẻ mẫu?", isPresented: $showingResetAlert) {
                Button("Huỷ", role: .cancel) {}
                Button("Khôi phục", role: .destructive) {
                    store.resetToSampleLibrary()
                }
            } message: {
                Text("Thao tác này sẽ xoá các thẻ hiện tại và nạp lại 5 thẻ tiếng Nhật mẫu.")
            }
        }
    }

    @ViewBuilder
    private var widgetPreviewCard: some View {
        if let card = previewInfo.card {
            let image = FlashCardPersistence.loadCardImage(fileName: card.imageFileName)

            HStack(spacing: 12) {
                Button {
                    FlashCardPersistence.moveCard(step: 1)
                    store.reloadFromDisk()
                    WidgetCenter.shared.reloadAllTimelines()
                    previewFlipped = false
                } label: {
                    ZStack(alignment: .bottom) {
                        if let image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 106, height: 136)
                                .clipped()
                        } else {
                            ZStack {
                                LinearGradient(
                                    colors: [card.wordType.badgeColor.opacity(0.88), card.wordType.badgeColor.opacity(0.48)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                Image(systemName: card.symbolFallback ?? "character.book.closed.fill")
                                    .font(.system(size: 36, weight: .semibold))
                                    .foregroundStyle(.white.opacity(0.92))
                                    .offset(y: -6)
                            }
                            .frame(width: 106, height: 136)
                        }

                        HStack {
                            Text("\(previewInfo.index + 1)/\(max(previewInfo.total, 1))")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                            Spacer(minLength: 2)
                            Text("Tiếp ›")
                                .font(.system(size: 11, weight: .bold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.black.opacity(0.48), in: Capsule())
                        .padding(6)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(card.wordType.shortLabel)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(card.wordType.badgeColor)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(card.wordType.badgeColor.opacity(0.15), in: Capsule())

                        Spacer()

                        Button {
                            FlashCardPersistence.toggleCurrentCardMastered()
                            store.reloadFromDisk()
                            WidgetCenter.shared.reloadAllTimelines()
                        } label: {
                            Image(systemName: "checkmark")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(card.isMastered ? .white : .primary)
                                .frame(width: 34, height: 34)
                                .background(
                                    card.isMastered ? Color.green : Color.primary.opacity(0.08),
                                    in: Circle()
                                )
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            previewFlipped.toggle()
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            if previewFlipped {
                                HStack(alignment: .firstTextBaseline, spacing: 5) {
                                    Text(card.japaneseWord)
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                        .foregroundStyle(.primary)
                                    if !card.displayReading.isEmpty {
                                        Text("(\(card.displayReading))")
                                            .font(.system(size: 12))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Text(card.vietnameseMeaning)
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundStyle(card.wordType.badgeColor)
                                    .lineLimit(2)

                                if !card.exampleJapanese.isEmpty {
                                    Text(card.exampleJapanese)
                                        .font(.system(size: 12.5, weight: .medium))
                                        .foregroundStyle(.primary)
                                        .lineLimit(2)
                                }
                                if !card.exampleVietnamese.isEmpty {
                                    Text(card.exampleVietnamese)
                                        .font(.system(size: 12))
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                Spacer(minLength: 0)
                            } else {
                                Spacer(minLength: 0)
                                if !card.displayReading.isEmpty {
                                    Text(card.displayReading)
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(.secondary)
                                }
                                Text(card.japaneseWord)
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.55)

                                if store.widgetSettings.showMeaningOnFront {
                                    Text(card.vietnameseMeaning)
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundStyle(card.wordType.badgeColor)
                                        .lineLimit(1)
                                    if !card.exampleJapanese.isEmpty {
                                        Text(card.exampleJapanese)
                                            .font(.system(size: 12))
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                    }
                                    Spacer(minLength: 0)
                                } else {
                                    Spacer(minLength: 2)
                                    HStack(spacing: 5) {
                                        Image(systemName: "eye.fill")
                                            .font(.system(size: 11, weight: .semibold))
                                        Text("Xem nghĩa & ví dụ")
                                            .font(.system(size: 12, weight: .semibold))
                                    }
                                    .foregroundStyle(.primary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(.primary.opacity(0.07), in: Capsule())
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(12)
            .frame(height: 162)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemGroupedBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
        } else {
            Text("Hãy thêm ít nhất 1 thẻ để xem trước Widget.")
                .foregroundStyle(.secondary)
        }
    }
}
