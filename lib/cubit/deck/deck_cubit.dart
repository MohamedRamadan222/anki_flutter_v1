import 'package:anki_flutter/cubit/deck/deck_state.dart';
import 'package:anki_flutter/data/models/deck_model.dart';
import 'package:anki_flutter/repository/flashcard_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DeckCubit extends Cubit<DeckState> {
  final FlashcardRepository repository;

  DeckCubit(this.repository) : super(DeckState.initial()) {
    loadDecks();
  }

  void loadDecks() {
    emit(state.copyWith(status: DeckStatus.loading));
    final decks = repository.getAllDecks();
    emit(state.copyWith(status: DeckStatus.loaded, decks: decks));
  }

  Future<void> addDeck(DeckModel deck) async {
    await repository.addDeck(deck);
    loadDecks();
  }

  Future<void> deleteDeck(String id) async {
    await repository.deleteDeck(id);
    loadDecks();
  }
}
