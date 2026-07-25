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
  static const _sage = Color(0xFF5B8A72);
  static const _sageSoft = Color(0xFFE8F0EA);
  static const _textDark = Color(0xFF2E3D36);
  static const _textMuted = Color(0xFF8A9A93);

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
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'New card',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _textDark),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: questionController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Question',
                filled: true,
                fillColor: _sageSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: answerController,
              decoration: InputDecoration(
                hintText: 'Answer',
                filled: true,
                fillColor: _sageSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _sage,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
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
                child: const Text('Add card'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteCardSheet(BuildContext context, CardModel card) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
            title: const Text('Delete card', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500)),
            onTap: () {
              context.read<CardCubit>().deleteCard(card.id, card.deckId);
              Navigator.pop(ctx);
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.deck.name,
          style: const TextStyle(fontWeight: FontWeight.w600, color: _textDark),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _sage,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StudySessionScreen(deck: widget.deck),
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                label: const Text('Start review'),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<CardCubit, CardState>(
              builder: (context, state) {
                if (state.status == CardStatus.loading) {
                  return Center(child: CircularProgressIndicator(color: _sage));
                }
                final cards = state.cards ?? [];
                if (cards.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.note_add_outlined, size: 48, color: _textMuted),
                        const SizedBox(height: 12),
                        Text('No cards yet', style: TextStyle(color: _textMuted, fontSize: 15)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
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
        backgroundColor: _sage,
        elevation: 0,
        onPressed: () => _showAddCardSheet(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}