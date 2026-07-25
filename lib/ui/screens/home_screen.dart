import 'package:anki_flutter/cubit/deck/deck_cubit.dart';
import 'package:anki_flutter/cubit/deck/deck_state.dart';
import 'package:anki_flutter/data/models/deck_model.dart';
import 'package:anki_flutter/ui/screens/cards_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _sage = Color(0xFF5B8A72);
  static const _sageSoft = Color(0xFFE8F0EA);
  static const _textDark = Color(0xFF2E3D36);
  static const _textMuted = Color(0xFF8A9A93);

  void _showAddDeckSheet(BuildContext context) {
    final controller = TextEditingController();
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
              'New deck',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Deck name',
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  if (controller.text.trim().isEmpty) return;
                  final deck = DeckModel()
                    ..id = const Uuid().v4()
                    ..name = controller.text.trim()
                    ..createdAt = DateTime.now();
                  context.read<DeckCubit>().addDeck(deck);
                  Navigator.pop(ctx);
                },
                child: const Text('Add deck'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDeckSheet(BuildContext context, DeckModel deck) {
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
            title: const Text(
              'Delete deck',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () {
              context.read<DeckCubit>().deleteDeck(deck.id);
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
        title: const Text(
          'My decks',
          style: TextStyle(fontWeight: FontWeight.w600, color: _textDark),
        ),
      ),
      body: BlocBuilder<DeckCubit, DeckState>(
        builder: (context, state) {
          if (state.status == DeckStatus.loading) {
            return Center(child: CircularProgressIndicator(color: _sage));
          }
          final decks = state.decks ?? [];
          if (decks.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.style_outlined, size: 48, color: _textMuted),
                  const SizedBox(height: 12),
                  Text(
                    'No decks yet',
                    style: TextStyle(color: _textMuted, fontSize: 15),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
            itemCount: decks.length,
            itemBuilder: (context, index) {
              final deck = decks[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _sageSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.style_outlined,
                      color: _sage,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    deck.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: _textDark,
                      fontSize: 15,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: _textMuted,
                    size: 20,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CardsScreens(deck: deck),
                      ),
                    );
                  },
                  onLongPress: () => _showDeleteDeckSheet(context, deck),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _sage,
        elevation: 0,
        onPressed: () => _showAddDeckSheet(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
