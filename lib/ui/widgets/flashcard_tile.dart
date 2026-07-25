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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Question",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),

            const SizedBox(height: 4),

            Text(
              card.question,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const Divider(height: 28),

            Text(
              "Answer",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),

            const SizedBox(height: 4),

            Text(card.answer, style: const TextStyle(fontSize: 16)),

            const SizedBox(height: 20),

            Row(
              children: [
                const Icon(Icons.schedule, size: 18, color: Colors.blueGrey),
                const SizedBox(width: 8),
                Text(
                  DateFormat('dd MMM yyyy').format(card.dueDate),
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
