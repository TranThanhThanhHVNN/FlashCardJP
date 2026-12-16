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
            illustrationPanel(card: card, width: 102)

            VStack(alignment: .leading, spacing: 5) {
                headerControls(card: card)

                if entry.isFlipped {
                    flippedContent(card: card)
                } else {
                    frontContent(card: card)
                }

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(12)
    }

    // MARK: - Large Widget (systemLarge)

    private func largeLayout(card: FlashCard) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                illustrationPanel(card: card, width: 112)
                    .frame(height: 112)

                VStack(alignment: .leading, spacing: 6) {
                    headerControls(card: card)
                    Text(card.japaneseWord)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                    if !card.displayReading.isEmpty {
                        Text(card.displayReading)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
            }

            Divider()

            if entry.isFlipped || entry.showMeaningOnFront {
                VStack(alignment: .leading, spacing: 6) {
                    Text(card.vietnameseMeaning)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    if !card.exampleJapanese.isEmpty {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Ví dụ:")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(card.exampleJapanese)
                                .font(.subheadline)
                                .lineLimit(2)
                            if !card.exampleVietnamese.isEmpty {
                                Text(card.exampleVietnamese)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                        }
                    }
                }
            } else {
                Spacer()
                HStack {
                    Spacer()
                    Button(intent: FlipCardIntent()) {
                        Label("Lật để xem nghĩa & ví dụ", systemImage: "arrow.triangle.2.circlepath")
                            .font(.subheadline.weight(.medium))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(card.wordType.badgeColor.opacity(0.14), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
                Spacer()
            }

            Spacer(minLength: 0)
        }
        .padding(14)
    }

    // MARK: - Shared Subviews

    private func illustrationPanel(card: FlashCard, width: CGFloat) -> some View {
        ZStack(alignment: .bottomLeading) {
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
                            card.wordType.badgeColor.opacity(0.85),
                            card.wordType.badgeColor.opacity(0.45)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    Image(systemName: card.symbolFallback ?? "character.book.closed.fill")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.92))
                }
                .frame(width: width)
                .frame(maxHeight: .infinity)
            }

            // Card counter pill in bottom-left of image
            HStack(spacing: 4) {
                Text("\(entry.cardIndex + 1)/\(max(entry.totalCards, 1))")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(.black.opacity(0.45), in: Capsule())
            .padding(6)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.primary.opacity(0.08), lineWidth: 0.5)
        )
    }

    private func headerControls(card: FlashCard) -> some View {
        HStack(spacing: 6) {
            Text(card.wordType.shortLabel)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(card.wordType.badgeColor)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(card.wordType.badgeColor.opacity(0.14), in: Capsule())
                .lineLimit(1)

            Spacer(minLength: 4)

            Button(intent: ToggleMasteredIntent()) {
                Image(systemName: card.isMastered ? "checkmark.circle.fill" : "checkmark.circle")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(card.isMastered ? .green : .secondary)
                    .frame(width: 24, height: 24)
                    .background(.primary.opacity(0.06), in: Circle())
            }
            .buttonStyle(.plain)

            Button(intent: FlipCardIntent()) {
                Image(systemName: entry.isFlipped ? "eye.slash.fill" : "eye.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(entry.isFlipped ? card.wordType.badgeColor : .primary)
                    .frame(width: 24, height: 24)
                    .background(.primary.opacity(0.06), in: Circle())
            }
            .buttonStyle(.plain)

            Button(intent: NextCardIntent()) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.primary)
                    .frame(width: 24, height: 24)
                    .background(.primary.opacity(0.09), in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private func frontContent(card: FlashCard) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            if !card.displayReading.isEmpty {
                Text(card.displayReading)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Text(card.japaneseWord)
                .font(.system(size: 25, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.55)
                .lineLimit(1)

            if entry.showMeaningOnFront {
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
                Spacer(minLength: 2)
                Button(intent: FlipCardIntent()) {
                    HStack(spacing: 4) {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 10))
                        Text("Xem nghĩa & câu ví dụ")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.primary.opacity(0.05), in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func flippedContent(card: FlashCard) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(card.japaneseWord)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .lineLimit(1)
                if !card.displayReading.isEmpty {
                    Text("(\(card.displayReading))")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Text(card.vietnameseMeaning)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(card.wordType.badgeColor)
                .lineLimit(2)
                .minimumScaleFactor(0.85)

            if !card.exampleJapanese.isEmpty {
                Text(card.exampleJapanese)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
            }

            if !card.exampleVietnamese.isEmpty {
                Text(card.exampleVietnamese)
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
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
