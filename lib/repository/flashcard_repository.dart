import 'package:anki_flutter/data/datasources/local_data_source.dart';
import 'package:anki_flutter/data/models/card_model.dart';
import 'package:anki_flutter/data/models/deck_model.dart';

class FlashcardRepository {
  final LocalDataSource localDataSource;

  FlashcardRepository(this.localDataSource);

  List<DeckModel> getAllDecks() => localDataSource.getAllDecks();

  Future<void> addDeck(DeckModel deck) => localDataSource.addDeck(deck);

  Future<void> deleteDeck(String id) => localDataSource.deleteDeck(id);

  //

  List<CardModel> getCardsByDeck(String deckId) =>
      localDataSource.getCardsByDeck(deckId);

  Future<void> addCard(CardModel card) => localDataSource.addCard(card);

  Future<void> updateCard(CardModel card) => localDataSource.updateCard(card);

  Future<void> deleteCard(String id) => localDataSource.deleteCard(id);
}
