import 'package:anki_flutter/cubit/card/card_state.dart';
import 'package:anki_flutter/data/models/card_model.dart';
import 'package:anki_flutter/repository/flashcard_repository.dart';
import 'package:anki_flutter/repository/spaced_repetition.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CardCubit extends Cubit<CardState> {
  final FlashcardRepository repository;

  CardCubit(this.repository) : super(CardState.initial());

  void loadCards(String deckId) {
    emit(state.copyWith(status: CardStatus.loading));
    final cards = repository.getCardsByDeck(deckId);
    emit(state.copyWith(status: CardStatus.loaded, cards: cards));
  }

  Future<void> addCard(CardModel card) async {
    await repository.addCard(card);
    loadCards(card.deckId);
  }

  Future<void> deleteCard(String id, String deckId) async {
    await repository.deleteCard(id);
    loadCards(deckId);
  }

  Future<void> reviewCard(CardModel card, ReviewRating rating) async {
    SpacedRepetition.applyReview(card, rating);
    await repository.updateCard(card);
    loadCards(card.deckId);
  }
}
