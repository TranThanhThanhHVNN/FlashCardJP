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
                    Label("4. Trên Widget có sẵn nút Đổi thẻ, Lật xem nghĩa & ví dụ, Đánh dấu đã thuộc.", systemImage: "4.circle")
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
                ZStack(alignment: .bottomLeading) {
                    if let image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 132)
                            .clipped()
                    } else {
                        ZStack {
                            LinearGradient(
                                colors: [card.wordType.badgeColor.opacity(0.85), card.wordType.badgeColor.opacity(0.45)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            Image(systemName: card.symbolFallback ?? "character.book.closed.fill")
                                .font(.system(size: 32, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.92))
                        }
                        .frame(width: 100, height: 132)
                    }

                    Text("\(previewInfo.index + 1)/\(max(previewInfo.total, 1))")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(.black.opacity(0.45), in: Capsule())
                        .padding(6)
                }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Text(card.wordType.shortLabel)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(card.wordType.badgeColor)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(card.wordType.badgeColor.opacity(0.14), in: Capsule())

                        Spacer()

                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                previewFlipped.toggle()
                            }
                        } label: {
                            Image(systemName: previewFlipped ? "eye.slash.fill" : "eye.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .frame(width: 24, height: 24)
                                .background(.primary.opacity(0.07), in: Circle())
                        }
                        .buttonStyle(.plain)

                        Button {
                            FlashCardPersistence.moveCard(step: 1)
                            store.reloadFromDisk()
                            WidgetCenter.shared.reloadAllTimelines()
                            previewFlipped = false
                        } label: {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 12, weight: .bold))
                                .frame(width: 24, height: 24)
                                .background(.primary.opacity(0.1), in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    if previewFlipped {
                        Text(card.vietnameseMeaning)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(card.wordType.badgeColor)
                            .lineLimit(2)

                        if !card.exampleJapanese.isEmpty {
                            Text(card.exampleJapanese)
                                .font(.system(size: 11, weight: .medium))
                                .lineLimit(2)
                        }
                        if !card.exampleVietnamese.isEmpty {
                            Text(card.exampleVietnamese)
                                .font(.system(size: 10.5))
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    } else {
                        if !card.displayReading.isEmpty {
                            Text(card.displayReading)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        Text(card.japaneseWord)
                            .font(.system(size: 25, weight: .bold, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)

                        if store.widgetSettings.showMeaningOnFront {
                            Text(card.vietnameseMeaning)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(card.wordType.badgeColor)
                                .lineLimit(1)
                            if !card.exampleJapanese.isEmpty {
                                Text(card.exampleJapanese)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                        } else {
                            Text("Chạm biểu tượng mắt để xem nghĩa & ví dụ")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer(minLength: 0)
                }
            }
            .padding(12)
            .frame(height: 156)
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
