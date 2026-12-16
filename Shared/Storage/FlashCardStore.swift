import Combine
import Foundation
import SwiftUI
import WidgetKit

@MainActor
final class FlashCardStore: ObservableObject {
    @Published private(set) var library: FlashCardLibrary

    init() {
        self.library = FlashCardPersistence.loadLibrary()
    }

    var decks: [FlashCardDeck] {
        library.decks
    }

    var widgetSettings: WidgetSettings {
        library.widgetSettings
    }

    func reloadFromDisk() {
        library = FlashCardPersistence.loadLibrary()
    }

    func saveAndSyncWidget() {
        FlashCardPersistence.saveLibrary(library)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Deck Operations

    func addDeck(name: String, description: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let newDeck = FlashCardDeck(
            name: trimmedName,
            description: description.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        library.decks.append(newDeck)
        if library.widgetSettings.selectedDeckID == nil {
            library.widgetSettings.selectedDeckID = newDeck.id
        }
        saveAndSyncWidget()
    }

    func deleteDeck(id: UUID) {
        if let deck = library.decks.first(where: { $0.id == id }) {
            for card in deck.cards {
                FlashCardPersistence.deleteCardImage(fileName: card.imageFileName)
            }
        }
        library.decks.removeAll { $0.id == id }
        if library.widgetSettings.selectedDeckID == id {
            library.widgetSettings.selectedDeckID = library.decks.first?.id
            library.widgetSettings.currentCardID = library.decks.first?.cards.first?.id
            library.widgetSettings.isFlipped = false
        }
        saveAndSyncWidget()
    }

    // MARK: - Card Operations

    func deck(for id: UUID) -> FlashCardDeck? {
        library.decks.first { $0.id == id }
    }

    func upsertCard(_ card: FlashCard, in deckID: UUID, newImageData: Data?, removeExistingImage: Bool) {
        guard let deckIndex = library.decks.firstIndex(where: { $0.id == deckID }) else { return }
        var updatedCard = card

        if removeExistingImage {
            FlashCardPersistence.deleteCardImage(fileName: updatedCard.imageFileName)
            updatedCard.imageFileName = nil
        }

        if let newImageData {
            FlashCardPersistence.deleteCardImage(fileName: updatedCard.imageFileName)
            updatedCard.imageFileName = FlashCardPersistence.saveCardImage(from: newImageData, cardID: updatedCard.id)
        }

        if let existingIndex = library.decks[deckIndex].cards.firstIndex(where: { $0.id == updatedCard.id }) {
            library.decks[deckIndex].cards[existingIndex] = updatedCard
        } else {
            library.decks[deckIndex].cards.append(updatedCard)
        }

        if library.widgetSettings.currentCardID == nil {
            library.widgetSettings.selectedDeckID = deckID
            library.widgetSettings.currentCardID = updatedCard.id
        }

        saveAndSyncWidget()
    }

    func deleteCards(at offsets: IndexSet, in deckID: UUID) {
        guard let deckIndex = library.decks.firstIndex(where: { $0.id == deckID }) else { return }
        let removedIDs = offsets.map { library.decks[deckIndex].cards[$0].id }
        for index in offsets {
            FlashCardPersistence.deleteCardImage(fileName: library.decks[deckIndex].cards[index].imageFileName)
        }
        library.decks[deckIndex].cards.remove(atOffsets: offsets)

        if let currentID = library.widgetSettings.currentCardID, removedIDs.contains(currentID) {
            library.widgetSettings.currentCardID = library.decks[deckIndex].cards.first?.id
            library.widgetSettings.isFlipped = false
        }
        saveAndSyncWidget()
    }

    func toggleMastered(cardID: UUID, in deckID: UUID) {
        guard let deckIndex = library.decks.firstIndex(where: { $0.id == deckID }),
              let cardIndex = library.decks[deckIndex].cards.firstIndex(where: { $0.id == cardID }) else {
            return
        }
        library.decks[deckIndex].cards[cardIndex].isMastered.toggle()
        saveAndSyncWidget()
    }

    func importCards(_ cards: [FlashCard], into deckID: UUID) {
        guard !cards.isEmpty,
              let deckIndex = library.decks.firstIndex(where: { $0.id == deckID }) else {
            return
        }
        library.decks[deckIndex].cards.append(contentsOf: cards)
        if library.widgetSettings.currentCardID == nil {
            library.widgetSettings.selectedDeckID = deckID
            library.widgetSettings.currentCardID = cards.first?.id
        }
        saveAndSyncWidget()
    }

    // MARK: - Widget Settings

    func selectWidgetDeck(_ deckID: UUID?) {
        library.widgetSettings.selectedDeckID = deckID
        let (_, cards) = FlashCardPersistence.activePool(in: library)
        library.widgetSettings.currentCardID = cards.first?.id
        library.widgetSettings.isFlipped = false
        saveAndSyncWidget()
    }

    func pinCardToWidget(_ card: FlashCard, in deckID: UUID) {
        library.widgetSettings.selectedDeckID = deckID
        library.widgetSettings.currentCardID = card.id
        library.widgetSettings.isFlipped = false
        saveAndSyncWidget()
    }

    func setShowMeaningOnFront(_ value: Bool) {
        library.widgetSettings.showMeaningOnFront = value
        saveAndSyncWidget()
    }

    func setOnlyUnmasteredInWidget(_ value: Bool) {
        library.widgetSettings.onlyUnmasteredInWidget = value
        saveAndSyncWidget()
    }

    func resetToSampleLibrary() {
        for deck in library.decks {
            for card in deck.cards {
                FlashCardPersistence.deleteCardImage(fileName: card.imageFileName)
            }
        }
        library = FlashCardLibrary.sampleLibrary()
        saveAndSyncWidget()
    }
}
