import SwiftUI

struct DeckListView: View {
    @EnvironmentObject private var store: FlashCardStore
    @State private var showingNewDeckSheet = false
    @State private var newDeckName = ""
    @State private var newDeckDescription = ""
    @State private var deckPendingDelete: FlashCardDeck?

    var body: some View {
        NavigationStack {
            List {
                if store.decks.isEmpty {
                    ContentUnavailableView(
                        "Chưa có bộ thẻ nào",
                        systemImage: "rectangle.stack.badge.plus",
                        description: Text("Nhấn nút + ở góc phải để tạo bộ flashcard tiếng Nhật đầu tiên.")
                    )
                } else {
                    ForEach(store.decks) { deck in
                        NavigationLink {
                            DeckDetailView(deckID: deck.id)
                        } label: {
                            deckRow(deck)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                deckPendingDelete = deck
                            } label: {
                                Label("Xoá", systemImage: "trash")
                            }
                        }
                        .contextMenu {
                            Button {
                                store.selectWidgetDeck(deck.id)
                            } label: {
                                Label("Chọn làm bộ thẻ Widget", systemImage: "rectangle.grid.1x2.fill")
                            }

                            Button(role: .destructive) {
                                deckPendingDelete = deck
                            } label: {
                                Label("Xoá bộ thẻ", systemImage: "trash")
                            }
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            store.deleteDeck(id: store.decks[index].id)
                        }
                    }
                }
            }
            .navigationTitle("Bộ thẻ Tiếng Nhật")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !store.decks.isEmpty {
                        EditButton()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        newDeckName = ""
                        newDeckDescription = ""
                        showingNewDeckSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .alert(
                "Xoá bộ thẻ?",
                isPresented: Binding(
                    get: { deckPendingDelete != nil },
                    set: { if !$0 { deckPendingDelete = nil } }
                ),
                presenting: deckPendingDelete
            ) { deck in
                Button("Huỷ", role: .cancel) {
                    deckPendingDelete = nil
                }
                Button("Xoá", role: .destructive) {
                    store.deleteDeck(id: deck.id)
                    deckPendingDelete = nil
                }
            } message: { deck in
                Text("Bộ thẻ \"\(deck.name)\" (\(deck.cards.count) thẻ) sẽ bị xoá vĩnh viễn.")
            }
            .sheet(isPresented: $showingNewDeckSheet) {
                NavigationStack {
                    Form {
                        Section("Thông tin bộ thẻ") {
                            TextField("Tên bộ thẻ (VD: Từ vựng N4)", text: $newDeckName)
                            TextField("Mô tả ngắn (tuỳ chọn)", text: $newDeckDescription)
                        }
                    }
                    .navigationTitle("Tạo bộ thẻ mới")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Huỷ") {
                                showingNewDeckSheet = false
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Tạo") {
                                store.addDeck(name: newDeckName, description: newDeckDescription)
                                showingNewDeckSheet = false
                            }
                            .disabled(newDeckName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }

    private func deckRow(_ deck: FlashCardDeck) -> some View {
        let isWidgetDeck = store.widgetSettings.selectedDeckID == deck.id
        let progress = deck.cards.isEmpty ? 0.0 : Double(deck.masteredCount) / Double(deck.cards.count)

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(deck.name)
                    .font(.headline)
                if isWidgetDeck {
                    Text("Widget")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Color.accentColor, in: Capsule())
                }
                Spacer()
                Text("\(deck.cards.count) thẻ")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if !deck.description.isEmpty {
                Text(deck.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            ProgressView(value: progress)
                .tint(.green)

            Text("Đã thuộc: \(deck.masteredCount)/\(deck.cards.count)")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
