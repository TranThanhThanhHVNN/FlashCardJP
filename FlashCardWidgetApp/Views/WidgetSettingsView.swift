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
                Section("Xem trước Widget (Cỡ Lớn)") {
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
                    Label("3. Tìm \"FlashCard Tiếng Nhật\" và chọn cỡ Lớn hoặc Ngang.", systemImage: "3.circle")
                    Label("4. Trên Widget: dùng 2 nút mũi tên ← → để chuyển từ, chạm chữ để xem nghĩa, chạm ✓ để đánh dấu thuộc.", systemImage: "4.circle")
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
            let visual = CardIllustrationResolver.resolve(for: card)

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    ZStack(alignment: .bottomLeading) {
                        if let image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 112, height: 112)
                                .clipped()
                        } else {
                            ZStack {
                                LinearGradient(
                                    colors: visual.gradientColors,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                Circle()
                                    .fill(.white.opacity(0.18))
                                    .frame(width: 72, height: 72)
                                Text(visual.emoji)
                                    .font(.system(size: 48))
                            }
                            .frame(width: 112, height: 112)
                        }

                        Text("\(previewInfo.index + 1)/\(max(previewInfo.total, 1))")
                            .font(.system(size: 10.5, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(.black.opacity(0.45), in: Capsule())
                            .padding(6)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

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

                        Spacer(minLength: 0)

                        if !card.displayReading.isEmpty {
                            Text(card.displayReading)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Text(card.japaneseWord)
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.55)
                    }
                    .frame(height: 112)
                }

                Divider()

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        previewFlipped.toggle()
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        if previewFlipped || store.widgetSettings.showMeaningOnFront {
                            Text(card.vietnameseMeaning)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(card.wordType.badgeColor)
                                .lineLimit(2)

                            if !card.exampleJapanese.isEmpty {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Ví dụ:")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                    Text(card.exampleJapanese)
                                        .font(.system(size: 13.5, weight: .medium))
                                        .foregroundStyle(.primary)
                                        .lineLimit(2)
                                    if !card.exampleVietnamese.isEmpty {
                                        Text(card.exampleVietnamese)
                                            .font(.system(size: 12))
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                    }
                                }
                            }
                        } else {
                            Spacer(minLength: 8)
                            HStack {
                                Spacer()
                                Label("Chạm vào đây để xem nghĩa & ví dụ", systemImage: "eye.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(.primary.opacity(0.07), in: Capsule())
                                Spacer()
                            }
                            Spacer(minLength: 8)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 92, alignment: .topLeading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                HStack(spacing: 10) {
                    Button {
                        FlashCardPersistence.moveCard(step: -1)
                        store.reloadFromDisk()
                        WidgetCenter.shared.reloadAllTimelines()
                        previewFlipped = false
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.primary)
                            .frame(width: 54, height: 36)
                            .background(.primary.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            previewFlipped.toggle()
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: previewFlipped ? "eye.slash.fill" : "eye.fill")
                                .font(.system(size: 12.5, weight: .semibold))
                            Text(previewFlipped ? "Ẩn nghĩa" : "Xem nghĩa & ví dụ")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(.primary.opacity(0.07), in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        FlashCardPersistence.moveCard(step: 1)
                        store.reloadFromDisk()
                        WidgetCenter.shared.reloadAllTimelines()
                        previewFlipped = false
                    } label: {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.primary)
                            .frame(width: 54, height: 36)
                            .background(.primary.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemGroupedBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
        } else {
            Text("Hãy thêm ít nhất 1 thẻ để xem trước Widget.")
                .foregroundStyle(.secondary)
        }
    }
}
