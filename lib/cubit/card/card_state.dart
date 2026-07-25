import 'package:anki_flutter/data/models/card_model.dart';

enum CardStatus { initial, loading, loaded }

class CardState {
  final CardStatus status;
  final List<CardModel>? cards;

  CardState({required this.status, this.cards});

  factory CardState.initial() {
    return CardState(status: CardStatus.initial);
  }

  CardState copyWith({CardStatus? status, List<CardModel>? cards}) {
    return CardState(status: status ?? this.status, cards: cards ?? this.cards);
  }
}
