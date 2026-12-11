import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/coach_turn_model.dart';
import '../providers/coach_provider.dart';
import '../widgets/mic_orb_button.dart';
import '../widgets/turn_feedback_card.dart';

class SpeakingArenaScreen extends StatefulWidget {
  const SpeakingArenaScreen({super.key});

  @override
  State<SpeakingArenaScreen> createState() => _SpeakingArenaScreenState();
}

class _SpeakingArenaScreenState extends State<SpeakingArenaScreen> {
  String panel = 'review';

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<CoachProvider>();
    final finished = coach.session?.status == 'COMPLETED';
    final title = coach.session?.lessonTitle ?? coach.session?.scenario ?? 'Speaking practice';
    final scores = _scores(coach.turns);
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        title: Text(title, maxLines: 2),
        actions: [
          TextButton(onPressed: coach.toggleSpeed, child: Text(coach.speed == 0.85 ? '0.85x' : '1x')),
          TextButton(onPressed: coach.session == null ? null : () => coach.finish(), child: const Text('End')),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                _SummaryCard(text: coach.session?.openingText ?? 'This conversation covers $title.'),
                const SizedBox(height: 12),
                _Segment(
                  panel: panel,
                  onChanged: (value) => setState(() => panel = value),
                ),
                if (coach.error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(coach.error!, style: const TextStyle(color: Colors.redAccent))),
                if (panel == 'review') ...[
                  const SizedBox(height: 12),
                  _ScoreCard(score: scores.overall, level: coach.session?.proficiencyLevel ?? 'Level'),
                  const SizedBox(height: 12),
                  _SkillCard(scores: scores),
                  const SizedBox(height: 12),
                  _FeedbackCard(text: _feedback(coach.turns)),
                ] else ...[
                  const SizedBox(height: 12),
                  if (coach.turns.isEmpty) const Text('Your turns will show up here after you speak.', style: TextStyle(color: Color(0xFF64748B))),
                  ...coach.turns.map((turn) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TurnFeedbackCard(
                      turn: turn,
                      onReplay: turn.audioBase64 == null ? null : () => coach.playBase64(turn.audioBase64!),
                    ),
                  )),
                ],
              ],
            ),
          ),
          if (!finished)
            ColoredBox(
              color: const Color(0xFF07110D),
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 28),
                child: MicOrbButton(recording: coach.recording, busy: coach.busy, onPressed: coach.toggleMic),
              ),
            ),
        ],
      ),
    );
  }
}

class _SkillScores {
  const _SkillScores({this.overall, this.speaking, this.vocabulary, this.grammar, this.fluency});

  final int? overall;
  final int? speaking;
  final int? vocabulary;
  final int? grammar;
  final int? fluency;
}

_SkillScores _scores(List<CoachTurnModel> turns) {
  int? avg(int? Function(CoachTurnModel turn) pick) {
    final values = turns.map(pick).whereType<int>().toList();
    if (values.isEmpty) return null;
    return (values.reduce((sum, value) => sum + value) / values.length).round();
  }

  final speakingValues = turns.map((turn) {
    final pair = [turn.clarityScore, turn.comprehensibilityScore].whereType<int>().toList();
    if (pair.isEmpty) return null;
    return (pair.reduce((sum, value) => sum + value) / pair.length).round();
  }).whereType<int>().toList();
  return _SkillScores(
    overall: avg((turn) => turn.overallScore ?? turn.fluencyScore),
    speaking: speakingValues.isEmpty ? null : (speakingValues.reduce((sum, value) => sum + value) / speakingValues.length).round(),
    vocabulary: avg((turn) => turn.vocabularyScore),
    grammar: avg((turn) => turn.grammarScore),
    fluency: avg((turn) => turn.fluencyScore),
  );
}

String _label(int? score) {
  if (score == null) return 'Not scored yet';
  if (score >= 90) return 'Outstanding';
  if (score >= 80) return 'Excellent';
  if (score >= 70) return 'Good';
  if (score >= 60) return 'Fair';
  return 'Keep going';
}

String _feedback(List<CoachTurnModel> turns) {
  for (final turn in turns.reversed) {
    if (turn.grammarExplanation.isNotEmpty) {
      final word = turn.vocabularyWord == null ? '' : ' A useful word is ${turn.vocabularyWord}.';
      return '${turn.grammarExplanation}$word';
    }
  }
  return 'Speak a few sentences. The coach will write what went well and what to practice next.';
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final shown = text.length > 90 ? '${text.substring(0, 87)}...' : text;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('⧉  Summary', style: TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(shown, style: const TextStyle(color: Color(0xFF64748B), height: 1.4)),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.panel, required this.onChanged});

  final String panel;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(String value, String label) {
      final selected = panel == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(value),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              boxShadow: selected ? const [BoxShadow(color: Color(0x14000000), blurRadius: 8)] : null,
            ),
            child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600, color: selected ? const Color(0xFF0F172A) : const Color(0xFF94A3B8))),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(16)),
      child: Row(children: [tab('review', 'Review'), tab('messages', 'messages')]),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score, required this.level});

  final int? score;
  final String level;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDCFCE7)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: (score ?? 0) / 100,
                  strokeWidth: 8,
                  backgroundColor: const Color(0xFFDCFCE7),
                  color: const Color(0xFF22C55E),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${score ?? '–'}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF16A34A))),
                    const Text('/100', style: TextStyle(fontSize: 11, color: Color(0xFF86EFAC))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_label(score), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Color(0xFF22C55E))),
                Text(score == null ? 'Speak to score this talk' : '$score% completed', style: const TextStyle(color: Color(0xFF64748B))),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(20)),
                  child: Text(level, style: const TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.w600, fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({required this.scores});

  final _SkillScores scores;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Skill Details', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _SkillTile(label: 'Speaking', value: scores.speaking, color: const Color(0xFF7C3AED))),
            const SizedBox(width: 8),
            Expanded(child: _SkillTile(label: 'Vocabulary', value: scores.vocabulary, color: const Color(0xFFF97316))),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _SkillTile(label: 'Grammar', value: scores.grammar, color: const Color(0xFF22C55E))),
            const SizedBox(width: 8),
            Expanded(child: _SkillTile(label: 'Fluency', value: scores.fluency, color: const Color(0xFFA78BFA))),
          ]),
        ],
      ),
    );
  }
}

class _SkillTile extends StatelessWidget {
  const _SkillTile({required this.label, required this.value, required this.color});

  final String label;
  final int? value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label  ${value == null ? '–' : '${value!.toStringAsFixed(1)}%'}', style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: (value ?? 0) / 100, minHeight: 6, backgroundColor: const Color(0xFFF1F5F9), color: color, borderRadius: BorderRadius.circular(8)),
        ],
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Feedback', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: Color(0xFF64748B), height: 1.45)),
        ],
      ),
    );
  }
}
