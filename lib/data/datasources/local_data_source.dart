import 'package:anki_flutter/data/models/card_model.dart';
import 'package:anki_flutter/data/models/deck_model.dart';
import 'package:hive/hive.dart';

class LocalDataSource {
  final Box<DeckModel> decksBox = Hive.box<DeckModel>('decksBox');
  final Box<CardModel> cardsBox = Hive.box<CardModel>('cardsBox');

  List<DeckModel> getAllDecks() => decksBox.values.toList();

  Future<void> addDeck(DeckModel deck) => decksBox.put(deck.id, deck);

  Future<void> deleteDeck(String id) => decksBox.delete(id);

  List<CardModel> getCardsByDeck(String deckId) =>
      cardsBox.values.where((c) => c.deckId == deckId).toList();

  Future<void> addCard(CardModel card) => cardsBox.put(card.id, card);

  Future<void> updateCard(CardModel card) => card.save();

  Future<void> deleteCard(String id) => cardsBox.delete(id);
}
