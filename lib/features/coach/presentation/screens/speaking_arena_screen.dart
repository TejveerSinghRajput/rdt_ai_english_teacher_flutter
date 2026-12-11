import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/coach_provider.dart';
import '../widgets/mic_orb_button.dart';
import '../widgets/turn_feedback_card.dart';

class SpeakingArenaScreen extends StatefulWidget {
  const SpeakingArenaScreen({super.key});

  @override
  State<SpeakingArenaScreen> createState() => _SpeakingArenaScreenState();
}

class _SpeakingArenaScreenState extends State<SpeakingArenaScreen> {
  String panel = 'chat';

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<CoachProvider>();
    final finished = coach.session?.status == 'COMPLETED';
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: Text(coach.session?.lessonTitle ?? coach.session?.scenario ?? 'Review'),
        actions: [
          TextButton(
            onPressed: () => coach.toggleSpeed(),
            child: Text(coach.speed == 0.85 ? '0.85x' : '1x'),
          ),
          TextButton(
            onPressed: coach.session == null ? null : () => coach.finish(),
            child: const Text('End'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (coach.session?.openingText != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(coach.session!.openingText!, style: const TextStyle(color: Colors.white)),
            ),
          if (coach.summary != null)
            Padding(padding: const EdgeInsets.all(16), child: Text(coach.summary!, style: const TextStyle(color: Color(0xFF34D399)))),
          if (coach.error != null)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(coach.error!, style: const TextStyle(color: Colors.redAccent))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: ['chat', 'learning', 'progress'].map((name) {
                return ChoiceChip(
                  label: Text(name),
                  selected: panel == name,
                  onSelected: (_) => setState(() => panel = name),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: coach.turns.map((turn) {
                if (panel == 'learning') {
                  return ListTile(
                    title: Text(turn.correctedText, style: const TextStyle(color: Colors.white)),
                    subtitle: Text('${turn.mistakeCategory ?? 'NONE'} ${turn.vocabularyWord ?? ''}', style: const TextStyle(color: Colors.white60)),
                  );
                }
                if (panel == 'progress') {
                  return ListTile(
                    title: Text('Overall ${turn.overallScore ?? turn.fluencyScore}', style: const TextStyle(color: Colors.white)),
                    subtitle: Text('Grammar ${turn.grammarScore ?? '-'} · clarity ${turn.clarityScore ?? '-'} · fluency ${turn.fluencyScore}', style: const TextStyle(color: Colors.white60)),
                  );
                }
                return TurnFeedbackCard(
                  turn: turn,
                  onReplay: turn.audioBase64 == null ? null : () => coach.playBase64(turn.audioBase64!),
                );
              }).toList(),
            ),
          ),
          if (!finished)
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: MicOrbButton(recording: coach.recording, busy: coach.busy, onPressed: coach.toggleMic),
            ),
        ],
      ),
    );
  }
}
