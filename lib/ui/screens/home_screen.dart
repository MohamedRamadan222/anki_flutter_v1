import 'package:anki_flutter/cubit/deck/deck_cubit.dart';
import 'package:anki_flutter/cubit/deck/deck_state.dart';
import 'package:anki_flutter/data/models/deck_model.dart';
import 'package:anki_flutter/ui/screens/cards_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showAddDeckSheet(BuildContext context) {
    final controller = TextEditingController();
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
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'deck name'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) return;
                final deck = DeckModel()
                  ..id = const Uuid().v4()
                  ..name = controller.text.trim()
                  ..createdAt = DateTime.now();
                context.read<DeckCubit>().addDeck(deck);
                Navigator.pop(ctx);
              },
              child: const Text('add deck'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDeckSheet(BuildContext context, DeckModel deck) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.delete, color: Colors.red),
          title: const Text('delete deck', style: TextStyle(color: Colors.red)),
          onTap: () {
            context.read<DeckCubit>().deleteDeck(deck.id);
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Home Screen'), centerTitle: true),
      body: BlocBuilder<DeckCubit, DeckState>(
        builder: (context, state) {
          if (state.status == DeckStatus.loading ) {
            return Center(child: CircularProgressIndicator());
          }
          final decks = state.decks ?? [];
          if (decks.isEmpty) {
            return const Center(child: Text('there is no decks yet'));
          }
          return ListView.builder(
            itemCount: decks.length,
            itemBuilder: (context, index) {
              final deck = decks[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(deck.name),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => CardsScreens(deck: deck)
                    ));
                  },
                  onLongPress: () => _showDeleteDeckSheet(context, deck),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDeckSheet(context),
        child: Icon(Icons.add),
      ),
    );
  }
}
