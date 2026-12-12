import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/coach_provider.dart';
import 'speaking_arena_screen.dart';

class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  Map<String, dynamic>? challenge;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final row = await context.read<CoachProvider>().repository.today();
        if (mounted) setState(() => challenge = row);
      } catch (err) {
        if (mounted) setState(() => error = err.toString());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<CoachProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(title: const Text('Daily challenge')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(challenge?['title']?.toString() ?? 'Today', style: const TextStyle(color: Colors.white, fontSize: 24)),
            const SizedBox(height: 8),
            Text(challenge?['prompt']?.toString() ?? '', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            Text('Streak ${challenge?['streak'] ?? 0} days', style: const TextStyle(color: Color(0xFF34D399))),
            if (error != null) Text(error!, style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 16),
            if (challenge != null)
              FilledButton(
                onPressed: coach.busy
                    ? null
                    : () async {
                        await coach.startChallenge(challenge!['challengeId'] as int);
                        if (context.mounted && coach.session != null) {
                          await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SpeakingArenaScreen()));
                        }
                      },
                child: const Text('Start speaking'),
              ),
          ],
        ),
      ),
    );
  }
}

class InterviewScreen extends StatelessWidget {
  const InterviewScreen({super.key});

  static const categories = {
    'HR': 'HR interview',
    'TECHNICAL': 'Technical interview',
    'PROJECT': 'Project explanation',
    'BEHAVIOURAL': 'Behavioural interview',
    'COMMUNICATION': 'Communication interview',
  };

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<CoachProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(title: const Text('Interview practice')),
      body: ListView(
        children: categories.entries.map((entry) {
          return ListTile(
            title: Text(entry.value, style: const TextStyle(color: Colors.white)),
            onTap: coach.busy
                ? null
                : () async {
                    await coach.startInterview(entry.key);
                    if (context.mounted && coach.session != null) {
                      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SpeakingArenaScreen()));
                    }
                  },
          );
        }).toList(),
      ),
    );
  }
}

class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({super.key});

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  List<Map<String, dynamic>> words = [];
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await context.read<CoachProvider>().repository.vocabulary();
      if (mounted) setState(() { words = rows; error = null; });
    } catch (err) {
      if (mounted) setState(() => error = err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(title: const Text('Vocabulary')),
      body: ListView(
        children: [
          if (error != null) Padding(padding: const EdgeInsets.all(16), child: Text(error!, style: const TextStyle(color: Colors.redAccent))),
          ...words.map((word) {
            return ListTile(
              title: Text(word['word']?.toString() ?? '', style: const TextStyle(color: Colors.white)),
              subtitle: Text(word['definition']?.toString() ?? '', style: const TextStyle(color: Colors.white60)),
              trailing: word['due'] == true
                  ? TextButton(
                      onPressed: () async {
                        try {
                          await context.read<CoachProvider>().repository.reviewWord(word['id'] as int);
                          await _load();
                        } catch (err) {
                          if (mounted) setState(() => error = err.toString());
                        }
                      },
                      child: const Text('Practiced'),
                    )
                  : null,
            );
          }),
        ],
      ),
    );
  }
}

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  Map<String, dynamic>? progress;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final row = await context.read<CoachProvider>().repository.progress();
        if (mounted) setState(() { progress = row; error = null; });
      } catch (err) {
        if (mounted) setState(() => error = err.toString());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mistakes = (progress?['mistakes'] as List<dynamic>? ?? []);
    final scores = (progress?['recentScores'] as List<dynamic>? ?? []);
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (error != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(error!, style: const TextStyle(color: Colors.redAccent))),
          Text('Streak ${progress?['streak'] ?? 0} · words ${progress?['vocabularyLearned'] ?? 0} · due ${progress?['dueReviews'] ?? 0}', style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 12),
          const Text('Recent scores', style: TextStyle(color: Colors.white70)),
          ...scores.map((row) => Text(Map<String, dynamic>.from(row as Map)['score'].toString(), style: const TextStyle(color: Colors.white))),
          const SizedBox(height: 12),
          const Text('Mistakes', style: TextStyle(color: Colors.white70)),
          ...mistakes.map((row) {
            final item = Map<String, dynamic>.from(row as Map);
            return Text('${item['category']} · ${item['count']}', style: const TextStyle(color: Colors.white));
          }),
        ],
      ),
    );
  }
}
