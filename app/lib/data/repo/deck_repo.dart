import '../models/deck.dart';
import '../models/card.dart';
import '../storage/file_store.dart';

class DeckRepo {
  static Future<List<Deck>> getAll() async {
    final filenames = await FileStore.listFiles(prefix: 'deck_');
    final decks = <Deck>[];

    for (final filename in filenames) {
      final json = await FileStore.readJson(filename);
      if (json != null) {
        decks.add(Deck.fromJson(json));
      }
    }

    decks.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return decks;
  }

  static Future<Deck?> getById(String id) async {
    final json = await FileStore.readJson('$id.json');
    return json != null ? Deck.fromJson(json) : null;
  }

  static Future<void> save(Deck deck) async {
    await FileStore.writeJson('${deck.id}.json', deck.toJson());
  }

  static Future<void> delete(String id) async {
    await FileStore.deleteFile('$id.json');
    // Also delete all cards in this deck
    await CardRepo.deleteByDeck(id);
  }
}

class CardRepo {
  static Future<List<Card>> getByDeck(String deckId) async {
    final filenames = await FileStore.listFiles(prefix: 'card_');
    final cards = <Card>[];

    for (final filename in filenames) {
      final json = await FileStore.readJson(filename);
      if (json != null) {
        final card = Card.fromJson(json);
        if (card.deckId == deckId) {
          cards.add(card);
        }
      }
    }

    cards.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return cards;
  }

  static Future<Card?> getById(String id) async {
    final json = await FileStore.readJson('$id.json');
    return json != null ? Card.fromJson(json) : null;
  }

  static Future<void> save(Card card) async {
    await FileStore.writeJson('${card.id}.json', card.toJson());
  }

  static Future<void> delete(String id) async {
    await FileStore.deleteFile('$id.json');
  }

  static Future<void> deleteByDeck(String deckId) async {
    final cards = await getByDeck(deckId);
    for (final card in cards) {
      await delete(card.id);
    }
  }

  static Future<List<Card>> getDueCards(String deckId) async {
    final cards = await getByDeck(deckId);
    final now = DateTime.now();
    final due = cards
        .where((c) => c.dueAt.isBefore(now) || c.dueAt.isAtSameMomentAs(now))
        .toList();

    // Deterministic ordering: dueAt, then box priority (lower box = higher priority), then createdAt
    due.sort((a, b) {
      final dateCompare = a.dueAt.compareTo(b.dueAt);
      if (dateCompare != 0) return dateCompare;

      final boxCompare = a.currentBox.compareTo(b.currentBox);
      if (boxCompare != 0) return boxCompare;

      return a.createdAt.compareTo(b.createdAt);
    });

    return due;
  }

  static Future<List<Card>> getAllDueCards() async {
    final filenames = await FileStore.listFiles(prefix: 'card_');
    final cards = <Card>[];

    for (final filename in filenames) {
      final json = await FileStore.readJson(filename);
      if (json != null) {
        cards.add(Card.fromJson(json));
      }
    }

    final now = DateTime.now();
    final due = cards
        .where((c) => c.dueAt.isBefore(now) || c.dueAt.isAtSameMomentAs(now))
        .toList();

    // Deterministic ordering: dueAt, then box priority (lower box = higher priority), then createdAt
    due.sort((a, b) {
      final dateCompare = a.dueAt.compareTo(b.dueAt);
      if (dateCompare != 0) return dateCompare;

      final boxCompare = a.currentBox.compareTo(b.currentBox);
      if (boxCompare != 0) return boxCompare;

      return a.createdAt.compareTo(b.createdAt);
    });

    return due;
  }

  static Future<List<Card>> getAllCardsByBox(int boxNumber) async {
    final filenames = await FileStore.listFiles(prefix: 'card_');
    final cards = <Card>[];

    for (final filename in filenames) {
      final json = await FileStore.readJson(filename);
      if (json != null) {
        final card = Card.fromJson(json);
        if (card.currentBox == boxNumber) {
          cards.add(card);
        }
      }
    }

    cards.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return cards;
  }

  static Future<Map<int, int>> getCardCountsByBox() async {
    final filenames = await FileStore.listFiles(prefix: 'card_');
    final counts = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

    for (final filename in filenames) {
      final json = await FileStore.readJson(filename);
      if (json != null) {
        final card = Card.fromJson(json);
        counts[card.currentBox] = (counts[card.currentBox] ?? 0) + 1;
      }
    }

    return counts;
  }
}
