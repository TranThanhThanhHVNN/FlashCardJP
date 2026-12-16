import SwiftUI
import UIKit

struct StudyHubView: View {
    @EnvironmentObject private var store: FlashCardStore
    @State private var selectedDeck: FlashCardDeck?

    var body: some View {
        NavigationStack {
            List {
                if store.decks.isEmpty {
                    ContentUnavailableView(
                        "Chưa có bộ thẻ để ôn",
                        systemImage: "graduationcap",
                        description: Text("Hãy tạo bộ thẻ ở tab Bộ thẻ trước.")
                    )
                } else {
                    ForEach(store.decks) { deck in
                        Button {
                            selectedDeck = deck
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(deck.name)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    Text("\(deck.cards.count) thẻ · \(deck.masteredCount) đã thuộc")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "play.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(Color.accentColor)
                            }
                            .padding(.vertical, 6)
                        }
                        .disabled(deck.cards.isEmpty)
                    }
                }
            }
            .navigationTitle("Ôn tập Flashcard")
            .fullScreenCover(item: $selectedDeck) { deck in
                StudySessionView(deck: deck)
            }
        }
    }
}

struct StudySessionView: View {
    @EnvironmentObject private var store: FlashCardStore
    @Environment(\.dismiss) private var dismiss

    let deck: FlashCardDeck

    @State private var currentIndex = 0
    @State private var isFlipped = false
    @State private var dragOffset: CGFloat = 0

    private var cards: [FlashCard] {
        store.deck(for: deck.id)?.cards ?? deck.cards
    }

    private var currentCard: FlashCard? {
        guard !cards.isEmpty, currentIndex < cards.count else { return nil }
        return cards[currentIndex]
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let card = currentCard {
                    HStack {
                        Text("Thẻ \(currentIndex + 1) / \(cards.count)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        if card.isMastered {
                            Label("Đã thuộc", systemImage: "checkmark.circle.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.green)
                        }
                    }
                    .padding(.horizontal)

                    ProgressView(value: Double(currentIndex + 1), total: Double(max(cards.count, 1)))
                        .padding(.horizontal)

                    Spacer(minLength: 4)

                    flashcardBody(card: card)
                        .padding(.horizontal)
                        .offset(x: dragOffset * 0.45)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
                                isFlipped.toggle()
                            }
                        }
                        .gesture(
                            DragGesture(minimumDistance: 24)
                                .onChanged { value in
                                    dragOffset = value.translation.width
                                }
                                .onEnded { value in
                                    if value.translation.width < -65 {
                                        move(by: 1)
                                    } else if value.translation.width > 65 {
                                        move(by: -1)
                                    }
                                    withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                                        dragOffset = 0
                                    }
                                }
                        )

                    Spacer(minLength: 4)

                    controlButtons(card: card)
                        .padding(.horizontal)
                        .padding(.bottom, 12)
                } else {
                    ContentUnavailableView("Bộ thẻ trống", systemImage: "rectangle.stack")
                }
            }
            .navigationTitle(deck.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Đóng") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func flashcardBody(card: FlashCard) -> some View {
        VStack(spacing: 16) {
            HStack {
                Text(card.wordType.rawValue)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(card.wordType.badgeColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(card.wordType.badgeColor.opacity(0.14), in: Capsule())

                Spacer()

                Button {
                    JapaneseSpeechHelper.shared.speak(isFlipped && !card.exampleJapanese.isEmpty ? card.exampleJapanese : card.japaneseWord)
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.title3)
                        .foregroundStyle(card.wordType.badgeColor)
                        .padding(8)
                        .background(card.wordType.badgeColor.opacity(0.12), in: Circle())
                }
            }

            if let image = FlashCardPersistence.loadCardImage(fileName: card.imageFileName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 165)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            } else {
                let visual = CardIllustrationResolver.resolve(for: card)
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: visual.gradientColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Circle()
                        .fill(.white.opacity(0.18))
                        .frame(width: 96, height: 96)
                    Text(visual.emoji)
                        .font(.system(size: 56))
                }
                .frame(height: 150)
            }

            if !isFlipped {
                VStack(spacing: 6) {
                    if !card.displayReading.isEmpty {
                        Text(card.displayReading)
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                    Text(card.japaneseWord)
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    Text("Chạm vào thẻ để xem nghĩa & câu ví dụ")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
                .padding(.vertical, 12)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(card.japaneseWord)
                            .font(.title3.bold())
                        if !card.displayReading.isEmpty {
                            Text("(\(card.displayReading))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text(card.vietnameseMeaning)
                        .font(.title2.bold())
                        .foregroundStyle(card.wordType.badgeColor)

                    if !card.exampleJapanese.isEmpty {
                        Divider()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Câu ví dụ")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(card.exampleJapanese)
                                .font(.body)
                            if !card.exampleVietnamese.isEmpty {
                                Text(card.exampleVietnamese)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 6)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 380)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
    }

    private func controlButtons(card: FlashCard) -> some View {
        HStack(spacing: 12) {
            Button {
                move(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 50, height: 50)
                    .background(Color(uiColor: .secondarySystemBackground), in: Circle())
            }

            Button {
                store.toggleMastered(cardID: card.id, in: deck.id)
            } label: {
                Label(
                    card.isMastered ? "Đã thuộc" : "Đánh dấu thuộc",
                    systemImage: card.isMastered ? "checkmark.circle.fill" : "checkmark.circle"
                )
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 50)
            }
            .buttonStyle(.borderedProminent)
            .tint(card.isMastered ? .green : .accentColor)

            Button {
                move(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .frame(width: 50, height: 50)
                    .background(Color(uiColor: .secondarySystemBackground), in: Circle())
            }
        }
    }

    private func move(by step: Int) {
        guard !cards.isEmpty else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            isFlipped = false
            currentIndex = (currentIndex + step + cards.count) % cards.count
        }
    }
}
