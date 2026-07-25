import 'package:anki_flutter/cubit/card/card_cubit.dart';
import 'package:anki_flutter/cubit/card/card_state.dart';
import 'package:anki_flutter/data/models/card_model.dart';
import 'package:anki_flutter/data/models/deck_model.dart';
import 'package:anki_flutter/ui/screens/study_session_screen.dart';
import 'package:anki_flutter/ui/widgets/flashcard_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class CardsScreens extends StatefulWidget {
  final DeckModel deck;

  const CardsScreens({super.key, required this.deck});

  @override
  State<CardsScreens> createState() => _CardsScreensState();
}

class _CardsScreensState extends State<CardsScreens> {
  @override
  void initState() {
    super.initState();
    context.read<CardCubit>().loadCards(widget.deck.id);
  }

  void _showAddCardSheet(BuildContext context) {
    final questionController = TextEditingController();
    final answerController = TextEditingController();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: questionController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'question'),
            ),
            SizedBox(height: 8),
            TextField(
              controller: answerController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'answer'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                if (questionController.text.trim().isEmpty ||
                    answerController.text.trim().isEmpty) {
                  return;
                }
                final card = CardModel()
                  ..id = const Uuid().v4()
                  ..deckId = widget.deck.id
                  ..question = questionController.text.trim()
                  ..answer = answerController.text.trim()
                  ..dueDate = DateTime.now();
                context.read<CardCubit>().addCard(card);
                Navigator.pop(ctx);
              },
              child: const Text('add card'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteCardSheet(BuildContext context, CardModel card) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.delete, color: Colors.red),
          title: const Text('delete card', style: TextStyle(color: Colors.red)),
          onTap: () {
            context.read<CardCubit>().deleteCard(card.id, card.deckId);
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('card screen')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StudySessionScreen(deck: widget.deck),
                  ),
                );
              },
              child: Text('start review'),
            ),
          ),
          Expanded(
            child: BlocBuilder<CardCubit, CardState>(
              builder: (context, state) {
                if (state.status == CardStatus.loading) {
                  return Center(child: CircularProgressIndicator());
                }
                final cards = state.cards ?? [];
                if (cards.isEmpty) {
                  return const Center(
                    child: Text('there is no cards in this deck yet'),
                  );
                }
                return ListView.builder(
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    return FlashcardTile(
                      card: card,
                      onLongPress: () {
                        _showDeleteCardSheet(context, card);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCardSheet(context),
        child: Icon(Icons.add),
      ),
    );
  }
}
