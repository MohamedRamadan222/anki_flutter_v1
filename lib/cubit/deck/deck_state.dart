import 'package:anki_flutter/data/models/deck_model.dart';

enum DeckStatus { initial, loading, loaded }

class DeckState {
  final DeckStatus status;
  final List<DeckModel>? decks;

  DeckState({required this.status, this.decks});

  factory DeckState.initial() {
    return DeckState(status: DeckStatus.initial);
  }

  DeckState copyWith({DeckStatus? status, List<DeckModel>? decks}) {
    return DeckState(status: status ?? this.status, decks: decks ?? this.decks);
  }
}
