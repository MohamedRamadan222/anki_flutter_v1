import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/card_model.dart';

class FlashcardTile extends StatelessWidget {
  const FlashcardTile({
    super.key,
    required this.card,
    this.onTap,
    this.onLongPress,
  });

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final CardModel card;

  static const _sage = Color(0xFF5B8A72);
  static const _sageSoft = Color(0xFFE8F0EA);
  static const _textDark = Color(0xFF2E3D36);
  static const _textMuted = Color(0xFF8A9A93);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'QUESTION',
              style: TextStyle(
                color: _textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              card.question,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _textDark),
            ),

            const SizedBox(height: 14),
            Divider(height: 1, color: Colors.grey.shade200),
            const SizedBox(height: 14),

            Text(
              'ANSWER',
              style: TextStyle(
                color: _textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              card.answer,
              style: const TextStyle(fontSize: 15, color: _textDark),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _sageSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule, size: 15, color: _sage),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('dd MMM yyyy').format(card.dueDate),
                    style: const TextStyle(color: _sage, fontSize: 12.5, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}