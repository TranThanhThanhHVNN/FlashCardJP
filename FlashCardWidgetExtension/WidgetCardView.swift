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
            illustrationPanel(card: card, width: 102, emojiSize: 44)

            VStack(alignment: .leading, spacing: 5) {
                headerControls(card: card, checkSize: 30)

                Button(intent: FlipCardIntent()) {
                    VStack(alignment: .leading, spacing: 2) {
                        if entry.isFlipped {
                            mediumFlippedContent(card: card)
                        } else {
                            mediumFrontContent(card: card)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                HStack(spacing: 6) {
                    Button(intent: PreviousCardIntent()) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.primary)
                            .frame(width: 40, height: 28)
                            .background(.primary.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button(intent: FlipCardIntent()) {
                        HStack(spacing: 4) {
                            Image(systemName: entry.isFlipped ? "eye.slash.fill" : "eye.fill")
                                .font(.system(size: 11, weight: .semibold))
                            Text(entry.isFlipped ? "Ẩn nghĩa" : "Xem nghĩa")
                                .font(.system(size: 11.5, weight: .semibold))
                        }
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, minHeight: 28)
                        .background(.primary.opacity(0.07), in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button(intent: NextCardIntent()) {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.primary)
                            .frame(width: 40, height: 28)
                            .background(.primary.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(12)
    }

    // MARK: - Large Widget (systemLarge - Screenshot 3 Layout)

    private func largeLayout(card: FlashCard) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                illustrationPanel(card: card, width: 116, emojiSize: 50)
                    .frame(height: 116)

                VStack(alignment: .leading, spacing: 6) {
                    headerControls(card: card, checkSize: 34)

                    Spacer(minLength: 0)

                    if !card.displayReading.isEmpty {
                        Text(card.displayReading)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    Text(card.japaneseWord)
                        .font(.system(size: 33, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                }
                .frame(height: 116)
            }

            Divider()

            Button(intent: FlipCardIntent()) {
                VStack(alignment: .leading, spacing: 6) {
                    if entry.isFlipped || entry.showMeaningOnFront {
                        Text(card.vietnameseMeaning)
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(card.wordType.badgeColor)
                            .lineLimit(2)
                            .minimumScaleFactor(0.85)

                        if !card.exampleJapanese.isEmpty {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Ví dụ:")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                Text(card.exampleJapanese)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                                if !card.exampleVietnamese.isEmpty {
                                    Text(card.exampleVietnamese)
                                        .font(.system(size: 12.5))
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }
                        }
                    } else {
                        Spacer(minLength: 4)
                        HStack {
                            Spacer()
                            Label("Chạm vào đây để xem nghĩa & ví dụ", systemImage: "eye.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(.primary.opacity(0.08), in: Capsule())
                            Spacer()
                        }
                        Spacer(minLength: 4)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Bottom Navigation Bar: <- | Xem/Ẩn nghĩa | ->
            HStack(spacing: 10) {
                Button(intent: PreviousCardIntent()) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.primary)
                        .frame(width: 58, height: 38)
                        .background(.primary.opacity(0.08), in: Capsule())
                }
                .buttonStyle(.plain)

                Button(intent: FlipCardIntent()) {
                    HStack(spacing: 6) {
                        Image(systemName: entry.isFlipped ? "eye.slash.fill" : "eye.fill")
                            .font(.system(size: 13, weight: .semibold))
                        Text(entry.isFlipped ? "Ẩn nghĩa" : "Xem nghĩa & ví dụ")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, minHeight: 38)
                    .background(.primary.opacity(0.07), in: Capsule())
                }
                .buttonStyle(.plain)

                Button(intent: NextCardIntent()) {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.primary)
                        .frame(width: 58, height: 38)
                        .background(.primary.opacity(0.08), in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
    }

    // MARK: - Shared Subviews

    private func illustrationPanel(card: FlashCard, width: CGFloat, emojiSize: CGFloat) -> some View {
        let visual = CardIllustrationResolver.resolve(for: card)

        return ZStack(alignment: .bottomLeading) {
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
                        colors: visual.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    Circle()
                        .fill(.white.opacity(0.18))
                        .frame(width: width * 0.64, height: width * 0.64)

                    Text(visual.emoji)
                        .font(.system(size: emojiSize))
                }
                .frame(width: width)
                .frame(maxHeight: .infinity)
            }

            Text("\(entry.cardIndex + 1)/\(max(entry.totalCards, 1))")
                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(.black.opacity(0.45), in: Capsule())
                .padding(6)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.primary.opacity(0.08), lineWidth: 0.5)
        )
    }

    private func headerControls(card: FlashCard, checkSize: CGFloat) -> some View {
        HStack(spacing: 6) {
            Text(card.wordType.shortLabel)
                .font(.system(size: 11.5, weight: .bold))
                .foregroundStyle(card.wordType.badgeColor)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(card.wordType.badgeColor.opacity(0.15), in: Capsule())
                .lineLimit(1)

            Spacer(minLength: 4)

            Button(intent: ToggleMasteredIntent()) {
                Image(systemName: "checkmark")
                    .font(.system(size: checkSize * 0.44, weight: .bold))
                    .foregroundStyle(card.isMastered ? .white : .primary)
                    .frame(width: checkSize, height: checkSize)
                    .background(
                        card.isMastered ? Color.green : Color.primary.opacity(0.08),
                        in: Circle()
                    )
            }
            .buttonStyle(.plain)
        }
    }

    private func mediumFrontContent(card: FlashCard) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Spacer(minLength: 0)
            if !card.displayReading.isEmpty {
                Text(card.displayReading)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Text(card.japaneseWord)
                .font(.system(size: 29, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.55)
                .lineLimit(1)

            if entry.showMeaningOnFront {
                Text(card.vietnameseMeaning)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(card.wordType.badgeColor)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
    }

    private func mediumFlippedContent(card: FlashCard) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(card.japaneseWord)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                if !card.displayReading.isEmpty {
                    Text("(\(card.displayReading))")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Text(card.vietnameseMeaning)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(card.wordType.badgeColor)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            if !card.exampleJapanese.isEmpty {
                Text(card.exampleJapanese)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }

            if !card.exampleVietnamese.isEmpty {
                Text(card.exampleVietnamese)
                    .font(.system(size: 11))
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
