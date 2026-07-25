# Anki Flutter

A simple flashcard app with spaced repetition, built with Flutter and Hive.

## What it does

- Create decks and add cards to them (question/answer pairs)
- Review due cards with a flip-to-reveal interface
- Rate how well you remembered each card (Forgot / Good / Easy)
- Review intervals adjust automatically based on your ratings, so cards you know well show up less often and cards you struggle with come back sooner

## Stack

- **Flutter** — UI
- **Hive** — local NoSQL storage
- **flutter_bloc (Cubit)** — state management
- **uuid** — generating unique IDs for decks/cards

## Architecture

Kept intentionally simple, four layers:

```
lib/
├── data/
│   ├── models/          # Hive models: DeckModel, CardModel
│   └── datasources/      # LocalDataSource — talks to Hive directly
├── repository/
│   ├── flashcard_repository.dart   # sits between data source and cubits
│   └── spaced_repetition.dart      # review algorithm
├── cubit/
│   ├── deck/             # DeckCubit + DeckState
│   └── card/             # CardCubit + CardState
└── ui/
    └── screens/
        ├── home_screen.dart          # list of decks
        ├── cards_screen.dart         # cards inside a deck
        └── study_session_screen.dart # review flow
```

No repository interfaces/abstractions beyond what's needed — this isn't meant to scale into something huge, just to be readable and easy to extend.

## Data model

**Deck**
- `id`, `name`, `createdAt`

**Card**
- `id`, `deckId`, `question`, `answer`
- `interval` — days until next review
- `easeFactor` — starts at 2.5, adjusts based on ratings
- `repetitions` — consecutive successful reviews
- `dueDate` — when the card should next appear
- `lastReviewed`

One deck has many cards, each card belongs to exactly one deck.

## Spaced repetition

A simplified version of SM-2. Three ratings instead of the usual four:

- **Forgot** — resets repetitions to 0, interval back to 1 day, ease factor drops slightly
- **Good** — interval grows following the classic SM-2 progression (1 day → 6 days → previous × ease factor)
- **Easy** — same idea but with a larger multiplier, and ease factor increases

See `repository/spaced_repetition.dart` for the exact numbers.

## Screens

**Home** — list of decks, tap to open, long-press to delete, `+` to add a new one via bottom sheet.

**Deck view** — list of cards in that deck, same add/delete pattern, plus a "Start review" button.

**Study session** — shows due cards one at a time. Tap the card to flip it and reveal the answer, then rate it. Progress bar at the top, "session complete" screen when there's nothing left to review.

## Running it

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

The `build_runner` step regenerates the Hive adapters (`*.g.dart` files) — needed any time a model changes.

## Notes / possible next steps

- No card/deck editing yet — you delete and re-add instead
- No stats screen (e.g. "cards due today" count)
- Ratings are hardcoded to 3 options by design, not a limitation of the algorithm itself