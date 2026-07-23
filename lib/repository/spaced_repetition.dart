import 'package:anki_flutter/data/models/card_model.dart';

enum ReviewRatting { forget, good, easy }

class SpacedRepetition {
  static void applyReview(CardModel card, ReviewRatting rating) {
    switch (rating) {
      case ReviewRatting.forget:
        card.repetitions - 0;
        card.interval = 1;
        card.easeFactor = (card.easeFactor - 0.2).clamp(1.3, 2.5);
        break;

      case ReviewRatting.good:
        card.repetitions += 1;
        if (card.repetitions == 1) {
          card.interval = 1;
        } else if (card.repetitions == 2) {
          card.interval = 6;
        } else {
          card.interval = (card.interval * card.easeFactor).round();
        }
        break;

      case ReviewRatting.easy:
        card.repetitions += 1;
        card.easeFactor = (card.easeFactor + 0.15).clamp(1.3, 3.0);
        if (card.repetitions <= 2) {
          card.interval = 4;
        } else {
          card.interval = (card.interval * card.easeFactor * 1.3).round();
        }
        break;
    }
    card.lastReviewed = DateTime.now();
    card.dueDate = DateTime.now().add(Duration(days: card.interval));
  }
}
