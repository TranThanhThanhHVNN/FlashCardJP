import Foundation
import UIKit

enum FlashCardPersistence {
    private static let libraryFileName = "flashcards_library.json"
    private static let imagesFolderName = "CardImages"

    static func resolution() -> AppGroupResolution {
        AppGroupResolver.resolve()
    }

    private static func baseDirectory() -> URL {
        let res = AppGroupResolver.resolve()
        let url = res.containerURL ?? FileManager.default.temporaryDirectory
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private static func libraryURL() -> URL {
        baseDirectory().appendingPathComponent(libraryFileName)
    }

    private static func imagesDirectory() -> URL {
        let dir = baseDirectory().appendingPathComponent(imagesFolderName, isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    static func loadLibrary() -> FlashCardLibrary {
        migrateLegacyDocumentsIfNeeded()
        let url = libraryURL()
        guard let data = try? Data(contentsOf: url) else {
            let sample = FlashCardLibrary.sampleLibrary()
            saveLibrary(sample)
            return sample
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode(FlashCardLibrary.self, from: data) {
            return decoded
        }

        let sample = FlashCardLibrary.sampleLibrary()
        saveLibrary(sample)
        return sample
    }

    private static func migrateLegacyDocumentsIfNeeded() {
        guard !Bundle.main.bundlePath.hasSuffix(".appex") else { return }
        let res = AppGroupResolver.resolve()
        guard res.isUsingAppGroup, let groupBase = res.containerURL else { return }

        let groupLibrary = groupBase.appendingPathComponent(libraryFileName)
        guard !FileManager.default.fileExists(atPath: groupLibrary.path) else { return }

        guard let docsBase = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return
        }
        let legacyLibrary = docsBase.appendingPathComponent(libraryFileName)
        guard FileManager.default.fileExists(atPath: legacyLibrary.path) else { return }

        try? FileManager.default.createDirectory(at: groupBase, withIntermediateDirectories: true)
        try? FileManager.default.copyItem(at: legacyLibrary, to: groupLibrary)

        let legacyImages = docsBase.appendingPathComponent(imagesFolderName, isDirectory: true)
        let groupImages = groupBase.appendingPathComponent(imagesFolderName, isDirectory: true)
        if FileManager.default.fileExists(atPath: legacyImages.path) {
            try? FileManager.default.createDirectory(at: groupImages, withIntermediateDirectories: true)
            if let files = try? FileManager.default.contentsOfDirectory(atPath: legacyImages.path) {
                for file in files {
                    let src = legacyImages.appendingPathComponent(file)
                    let dst = groupImages.appendingPathComponent(file)
                    if !FileManager.default.fileExists(atPath: dst.path) {
                        try? FileManager.default.copyItem(at: src, to: dst)
                    }
                }
            }
        }
    }

    static func saveLibrary(_ library: FlashCardLibrary) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(library) else { return }
        try? data.write(to: libraryURL(), options: [.atomic])
    }

    // MARK: - Card Image Storage (Downscaled for WidgetKit memory limits)

    static func saveCardImage(from rawData: Data, cardID: UUID) -> String? {
        guard let original = UIImage(data: rawData) else { return nil }
        let resized = resizeImageIfNeeded(original, maxDimension: 420)
        guard let jpegData = resized.jpegData(compressionQuality: 0.78) else { return nil }

        let fileName = "\(cardID.uuidString).jpg"
        let fileURL = imagesDirectory().appendingPathComponent(fileName)
        do {
            try jpegData.write(to: fileURL, options: [.atomic])
            return fileName
        } catch {
            return nil
        }
    }

    static func loadCardImage(fileName: String?) -> UIImage? {
        guard let fileName, !fileName.isEmpty else { return nil }
        let fileURL = imagesDirectory().appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }

    static func deleteCardImage(fileName: String?) {
        guard let fileName, !fileName.isEmpty else { return }
        let fileURL = imagesDirectory().appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: fileURL)
    }

    private static func resizeImageIfNeeded(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let longestSide = max(size.width, size.height)
        guard longestSide > maxDimension, longestSide > 0 else {
            return image
        }

        let scale = maxDimension / longestSide
        let targetSize = CGSize(width: floor(size.width * scale), height: floor(size.height * scale))
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1.0
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }

    // MARK: - Active Widget Card Resolution & Mutation

    static func activePool(in library: FlashCardLibrary) -> (deck: FlashCardDeck?, cards: [FlashCard]) {
        let targetDeck: FlashCardDeck?
        if let selectedID = library.widgetSettings.selectedDeckID,
           let matched = library.decks.first(where: { $0.id == selectedID }) {
            targetDeck = matched
        } else {
            targetDeck = library.decks.first
        }

        let allCards = targetDeck?.cards ?? library.decks.flatMap(\.cards)
        if library.widgetSettings.onlyUnmasteredInWidget {
            let unmastered = allCards.filter { !$0.isMastered }
            return (targetDeck, unmastered.isEmpty ? allCards : unmastered)
        }
        return (targetDeck, allCards)
    }

    static func currentWidgetCard(in library: FlashCardLibrary) -> (deckName: String, card: FlashCard?, index: Int, total: Int) {
        let (deck, cards) = activePool(in: library)
        let deckName = deck?.name ?? "FlashCard JP"
        guard !cards.isEmpty else {
            return (deckName, nil, 0, 0)
        }

        if let currentID = library.widgetSettings.currentCardID,
           let idx = cards.firstIndex(where: { $0.id == currentID }) {
            return (deckName, cards[idx], idx, cards.count)
        }

        return (deckName, cards[0], 0, cards.count)
    }

    static func toggleFlip() {
        var library = loadLibrary()
        library.widgetSettings.isFlipped.toggle()
        saveLibrary(library)
    }

    static func moveCard(step: Int) {
        var library = loadLibrary()
        let (_, cards) = activePool(in: library)
        guard !cards.isEmpty else { return }

        let currentIndex: Int
        if let currentID = library.widgetSettings.currentCardID,
           let idx = cards.firstIndex(where: { $0.id == currentID }) {
            currentIndex = idx
        } else {
            currentIndex = 0
        }

        let nextIndex = (currentIndex + step + cards.count) % cards.count
        library.widgetSettings.currentCardID = cards[nextIndex].id
        library.widgetSettings.isFlipped = false
        saveLibrary(library)
    }

    static func toggleCurrentCardMastered() {
        var library = loadLibrary()
        let (_, cards) = activePool(in: library)
        guard !cards.isEmpty else { return }

        let currentID = library.widgetSettings.currentCardID ?? cards[0].id
        for deckIdx in library.decks.indices {
            if let cardIdx = library.decks[deckIdx].cards.firstIndex(where: { $0.id == currentID }) {
                library.decks[deckIdx].cards[cardIdx].isMastered.toggle()
                break
            }
        }
        saveLibrary(library)
    }
}
