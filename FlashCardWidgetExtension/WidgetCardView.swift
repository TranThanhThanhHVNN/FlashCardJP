import AppIntents
import SwiftUI
import UIKit
import WidgetKit

struct FlashCardEntry: TimelineEntry {
    let date: Date
    let deckName: String
    let card: FlashCard?
    let cardIndex: Int
    let totalCards: Int
    let isFlipped: Bool
    let showMeaningOnFront: Bool
    let cardImage: UIImage?
}

struct WidgetCardView: View {
    let entry: FlashCardEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            if let card = entry.card {
                switch family {
                case .systemLarge:
                    largeLayout(card: card)
                default:
                    mediumHorizontalLayout(card: card)
                }
            } else {
                emptyStateView
            }
        }
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [
                    Color(uiColor: .systemBackground),
                    Color(uiColor: .secondarySystemBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    // MARK: - Wide Horizontal Widget (systemMedium)

    private func mediumHorizontalLayout(card: FlashCard) -> some View {
        HStack(spacing: 12) {
            // Tap anywhere on the left illustration panel to move to the next card
            Button(intent: NextCardIntent()) {
                illustrationPanel(card: card, width: 106)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 6) {
                headerControls(card: card)

                // Tap anywhere on the vocabulary area to flip front/back
                Button(intent: FlipCardIntent()) {
                    VStack(alignment: .leading, spacing: 4) {
                        if entry.isFlipped {
                            flippedContent(card: card)
                        } else {
                            frontContent(card: card)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(12)
    }

    // MARK: - Large Widget (systemLarge)

    private func largeLayout(card: FlashCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Button(intent: NextCardIntent()) {
                    illustrationPanel(card: card, width: 118)
                        .frame(height: 118)
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 6) {
                    headerControls(card: card)
                    if !card.displayReading.isEmpty {
                        Text(card.displayReading)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    Text(card.japaneseWord)
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .minimumScaleFactor(0.55)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
            }

            Divider()

            Button(intent: FlipCardIntent()) {
                VStack(alignment: .leading, spacing: 6) {
                    if entry.isFlipped || entry.showMeaningOnFront {
                        Text(card.vietnameseMeaning)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(card.wordType.badgeColor)
                            .lineLimit(2)

                        if !card.exampleJapanese.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Ví dụ:")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                Text(card.exampleJapanese)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                                if !card.exampleVietnamese.isEmpty {
                                    Text(card.exampleVietnamese)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }
                        }
                    } else {
                        Spacer(minLength: 8)
                        HStack {
                            Spacer()
                            Label("Chạm để xem nghĩa & ví dụ", systemImage: "eye.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(.primary.opacity(0.08), in: Capsule())
                            Spacer()
                        }
                        Spacer(minLength: 8)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(14)
    }

    // MARK: - Shared Subviews

    private func illustrationPanel(card: FlashCard, width: CGFloat) -> some View {
        ZStack(alignment: .bottom) {
            if let image = entry.cardImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: width)
                    .frame(maxHeight: .infinity)
                    .clipped()
            } else {
                ZStack {
                    LinearGradient(
                        colors: [
                            card.wordType.badgeColor.opacity(0.88),
                            card.wordType.badgeColor.opacity(0.48)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    Image(systemName: card.symbolFallback ?? "character.book.closed.fill")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.92))
                        .offset(y: -6)
                }
                .frame(width: width)
                .frame(maxHeight: .infinity)
            }

            // Card counter + tap-to-next hint pill
            HStack {
                Text("\(entry.cardIndex + 1)/\(max(entry.totalCards, 1))")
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
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.primary.opacity(0.08), lineWidth: 0.5)
        )
    }

    private func headerControls(card: FlashCard) -> some View {
        HStack(spacing: 8) {
            Text(card.wordType.shortLabel)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(card.wordType.badgeColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(card.wordType.badgeColor.opacity(0.15), in: Capsule())
                .lineLimit(1)

            Spacer(minLength: 4)

            Button(intent: ToggleMasteredIntent()) {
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
    }

    private func frontContent(card: FlashCard) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Spacer(minLength: 0)

            if !card.displayReading.isEmpty {
                Text(card.displayReading)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Text(card.japaneseWord)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.55)
                .lineLimit(1)

            if entry.showMeaningOnFront {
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

    private func flippedContent(card: FlashCard) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(card.japaneseWord)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                if !card.displayReading.isEmpty {
                    Text("(\(card.displayReading))")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Text(card.vietnameseMeaning)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(card.wordType.badgeColor)
                .lineLimit(2)
                .minimumScaleFactor(0.8)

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
        }
    }

    private var emptyStateView: some View {
        HStack(spacing: 12) {
            Image(systemName: "rectangle.stack.badge.plus")
                .font(.system(size: 32))
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 4) {
                Text("Chưa có thẻ Flashcard")
                    .font(.headline)
                Text("Mở app FlashCard JP để thêm từ vựng tiếng Nhật mới.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
    }
}
