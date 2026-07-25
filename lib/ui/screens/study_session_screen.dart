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
  static const _sage = Color(0xFF5B8A72);
  static const _sageSoft = Color(0xFFE8F0EA);
  static const _textDark = Color(0xFF2E3D36);
  static const _textMuted = Color(0xFF8A9A93);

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
      appBar: AppBar(
        title: Text(
          widget.deck.name,
          style: const TextStyle(fontWeight: FontWeight.w600, color: _textDark),
        ),
        centerTitle: true,
      ),
      body: isFinished
          ? _buildFinishedView()
          : _buildCardView(_dueCards[_currentIndex]),
    );
  }

  Widget _buildFinishedView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: _sageSoft, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, color: _sage, size: 36),
            ),
            const SizedBox(height: 20),
            const Text(
              'Session complete',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: _textDark),
            ),
            const SizedBox(height: 8),
            Text(
              'You reviewed all due cards in this deck.',
              style: TextStyle(color: _textMuted, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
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
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to deck'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardView(CardModel card) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _currentIndex / _dueCards.length,
              minHeight: 6,
              backgroundColor: _sageSoft,
              valueColor: const AlwaysStoppedAnimation(_sage),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${_currentIndex + 1} of ${_dueCards.length}',
            style: TextStyle(color: _textMuted, fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 28),

          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _isFlipped = !_isFlipped),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                alignment: Alignment.center,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        card.question,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: _textDark,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (_isFlipped) ...[
                        const SizedBox(height: 20),
                        Container(height: 1, width: 60, color: _sageSoft),
                        const SizedBox(height: 20),
                        Text(
                          card.answer,
                          style: TextStyle(fontSize: 15, color: _textMuted),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          if (!_isFlipped)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                'Tap card to reveal answer',
                style: TextStyle(color: _textMuted, fontSize: 13),
              ),
            ),

          const SizedBox(height: 20),

          if (_isFlipped)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _submitReview(ReviewRating.forgot),
                    child: const Text('Forgot'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _sage,
                      side: const BorderSide(color: _sage),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _submitReview(ReviewRating.good),
                    child: const Text('Good'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _sage,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    onPressed: () => _submitReview(ReviewRating.easy),
                    child: const Text('Easy'),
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