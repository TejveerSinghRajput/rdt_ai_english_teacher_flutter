import 'package:flutter/material.dart';

import '../../data/models/coach_turn_model.dart';

class TurnFeedbackCard extends StatelessWidget {
  const TurnFeedbackCard({super.key, required this.turn, this.onReplay});

  final CoachTurnModel turn;
  final VoidCallback? onReplay;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF111827),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('You said', style: TextStyle(color: Colors.white60, fontSize: 12)),
            Text(turn.userTranscript, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            Text('${turn.fillerWordCount} filler words', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 8),
            _block('Grammar fix', turn.correctedText, turn.grammarExplanation, const Color(0xFF064E3B)),
            const SizedBox(height: 8),
            _block('Natural phrasing', turn.naturalPhrasing, '', const Color(0xFF0C4A6E)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(turn.aiReplyText, style: const TextStyle(color: Colors.white))),
                Text('${turn.fluencyScore}', style: const TextStyle(color: Color(0xFF34D399), fontWeight: FontWeight.bold)),
                if (onReplay != null) IconButton(onPressed: onReplay, icon: const Icon(Icons.replay, color: Colors.white)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _block(String title, String body, String note, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(body, style: const TextStyle(color: Colors.white)),
          if (note.isNotEmpty) Text(note, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
