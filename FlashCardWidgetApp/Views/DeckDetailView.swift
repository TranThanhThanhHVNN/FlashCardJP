import SwiftUI
import UIKit

struct DeckDetailView: View {
    @EnvironmentObject private var store: FlashCardStore
    let deckID: UUID

    @State private var showingAddCard = false
    @State private var editingCard: FlashCard?
    @State private var showingImportSheet = false
    @State private var showingStudySheet = false

    private var deck: FlashCardDeck? {
        store.deck(for: deckID)
    }

    var body: some View {
        Group {
            if let deck {
                List {
                    if !deck.cards.isEmpty {
                        Section {
                            Button {
                                showingStudySheet = true
                            } label: {
                                Label("Ôn tập bộ thẻ này (\(deck.cards.count) thẻ)", systemImage: "play.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding(.vertical, 6)
                            }
                            .buttonStyle(.borderedProminent)
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowBackground(Color.clear)
                        }
                    }

                    Section("Danh sách thẻ (\(deck.cards.count))") {
                        if deck.cards.isEmpty {
                            ContentUnavailableView(
                                "Bộ thẻ đang trống",
                                systemImage: "square.on.square.dashed",
                                description: Text("Nhấn + để thêm thẻ mới hoặc Import nhanh nhiều từ.")
                            )
                        } else {
                            ForEach(deck.cards) { card in
                                cardRow(card, in: deck)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        editingCard = card
                                    }
                                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                        Button {
                                            store.toggleMastered(cardID: card.id, in: deck.id)
                                        } label: {
                                            Label(
                                                card.isMastered ? "Chưa thuộc" : "Đã thuộc",
                                                systemImage: card.isMastered ? "arrow.uturn.backward" : "checkmark"
                                            )
                                        }
                                        .tint(card.isMastered ? .orange : .green)
                                    }
                                    .contextMenu {
                                        Button {
                                            store.pinCardToWidget(card, in: deck.id)
                                        } label: {
                                            Label("Ghim thẻ này lên Widget", systemImage: "pin.fill")
                                        }

                                        Button {
                                            store.toggleMastered(cardID: card.id, in: deck.id)
                                        } label: {
                                            Label(
                                                card.isMastered ? "Đánh dấu chưa thuộc" : "Đánh dấu đã thuộc",
                                                systemImage: card.isMastered ? "circle" : "checkmark.circle.fill"
                                            )
                                        }

                                        Button {
                                            editingCard = card
                                        } label: {
                                            Label("Chỉnh sửa", systemImage: "pencil")
                                        }
                                    }
                            }
                            .onDelete { offsets in
                                store.deleteCards(at: offsets, in: deck.id)
                            }
                        }
                    }
                }
                .navigationTitle(deck.name)
                .toolbar {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button {
                            showingImportSheet = true
                        } label: {
                            Image(systemName: "square.and.arrow.down")
                        }

                        Button {
                            showingAddCard = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
                .sheet(isPresented: $showingAddCard) {
                    CardEditorView(deckID: deck.id, existingCard: nil)
                }
                .sheet(item: $editingCard) { card in
                    CardEditorView(deckID: deck.id, existingCard: card)
                }
                .sheet(isPresented: $showingImportSheet) {
                    ImportCardsView(deckID: deck.id)
                }
                .fullScreenCover(isPresented: $showingStudySheet) {
                    StudySessionView(deck: deck)
                }
            } else {
                ContentUnavailableView("Không tìm thấy bộ thẻ", systemImage: "exclamationmark.triangle")
            }
        }
    }

    private func cardRow(_ card: FlashCard, in deck: FlashCardDeck) -> some View {
        let isPinnedOnWidget = store.widgetSettings.currentCardID == card.id

        return HStack(spacing: 12) {
            cardThumbnail(card)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(card.japaneseWord)
                        .font(.headline)
                    if !card.displayReading.isEmpty {
                        Text(card.displayReading)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if isPinnedOnWidget {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundStyle(Color.accentColor)
                    }
                }

                Text(card.vietnameseMeaning)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(card.wordType.shortLabel)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(card.wordType.badgeColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(card.wordType.badgeColor.opacity(0.14), in: Capsule())

                    if !card.exampleJapanese.isEmpty {
                        Text(card.exampleJapanese)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }

            Spacer()

            if card.isMastered {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func cardThumbnail(_ card: FlashCard) -> some View {
        if let uiImage = FlashCardPersistence.loadCardImage(fileName: card.imageFileName) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        } else {
            let visual = CardIllustrationResolver.resolve(for: card)
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: visual.gradientColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text(visual.emoji)
                    .font(.title2)
            }
            .frame(width: 52, height: 52)
        }
    }
}
