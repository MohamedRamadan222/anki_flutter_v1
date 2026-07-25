import 'package:anki_flutter/cubit/card/card_cubit.dart';
import 'package:anki_flutter/data/models/card_model.dart';
import 'package:anki_flutter/data/models/deck_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repository/spaced_repetition.dart';

class StudySessionScreen extends StatefulWidget {
  final DeckModel deck;

  const StudySessionScreen({super.key, required this.deck});

  @override
  State<StudySessionScreen> createState() => _StudySessionScreenState();
}

class _StudySessionScreenState extends State<StudySessionScreen> {
  bool _isFlipped = false;
  int _currentIndex = 0;
  late List<CardModel> _dueCards;

  @override
  void initState() {
    super.initState();
    final allCards = context.read<CardCubit>().repository.getCardsByDeck(
      widget.deck.id,
    );
    _dueCards = allCards
        .where((c) => c.dueDate.isBefore(DateTime.now()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isFinished = _currentIndex >= _dueCards.length;
    return Scaffold(
      appBar: AppBar(title: Text('STUDY'), centerTitle: true),
      body: isFinished
          ? _buildFinishedView()
          : _buildCardView(_dueCards[_currentIndex]),
    );
  }

  Widget _buildFinishedView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Session complete',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            const Text('You reviewed all due cards in this deck.'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('back to deck'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardView(CardModel card) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          LinearProgressIndicator(value: _currentIndex / _dueCards.length),
          const SizedBox(height: 8),
          Text('${_currentIndex + 1} of ${_dueCards.length}'),
          const SizedBox(height: 24),

          GestureDetector(
            onTap: () => setState(() => _isFlipped = !_isFlipped),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    card.question,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_isFlipped) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    Text(
                      card.answer,
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (!_isFlipped)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'Tap card to reveal answer',
                style: TextStyle(color: Colors.grey),
              ),
            ),

          const Spacer(),
          if (_isFlipped)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _submitReview(ReviewRating.forgot),
                    child: const Text('Forgot'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _submitReview(ReviewRating.easy),
                    child: const Text('Easy'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _submitReview(ReviewRating.good),
                    child: const Text('Good'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _submitReview(ReviewRating rating) {
    final card = _dueCards[_currentIndex];
    context.read<CardCubit>().reviewCard(card, rating);
    setState(() {
      _isFlipped = false;
      _currentIndex++;
    });
  }
}
