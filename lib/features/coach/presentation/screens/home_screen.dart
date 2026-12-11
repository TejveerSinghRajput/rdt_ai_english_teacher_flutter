import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/coach_provider.dart';
import 'session_history_screen.dart';
import 'speaking_arena_screen.dart';

const scenarios = {
  'JOB_INTERVIEW': 'Job Interview',
  'DAILY_STANDUP': 'Daily Standup',
  'CLIENT_CALL': 'Client Call',
  'CASUAL_CHAT': 'Casual Chat',
  'TRAVEL_DINING': 'Travel & Dining',
};

const levels = ['BEGINNER', 'INTERMEDIATE', 'ADVANCED'];
const voices = ['af_bella', 'am_michael', 'bf_emma'];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CoachProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<CoachProvider>();
    final completed = coach.history.where((item) => item.status == 'COMPLETED').toList();
    final average = completed.isEmpty
        ? 0
        : (completed.map((item) => item.overallFluencyScore ?? 0).reduce((a, b) => a + b) / completed.length).round();
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const Text('AI English Coach'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SessionHistoryScreen())),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Average fluency $average · ${completed.length} completed', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          ...scenarios.entries.map((entry) => ListTile(
                title: Text(entry.value, style: const TextStyle(color: Colors.white)),
                trailing: coach.scenario == entry.key ? const Icon(Icons.check, color: Color(0xFF34D399)) : null,
                onTap: () => coach.chooseScenario(entry.key),
              )),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: levels.map((item) => ChoiceChip(
                  label: Text(item),
                  selected: coach.level == item,
                  onSelected: (_) => coach.chooseLevel(item),
                )).toList(),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: voices.map((item) => ChoiceChip(
                  label: Text(item),
                  selected: coach.voiceId == item,
                  onSelected: (_) => coach.chooseVoice(item),
                )).toList(),
          ),
          if (coach.error != null) Text(coach.error!, style: const TextStyle(color: Colors.redAccent)),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: coach.busy
                ? null
                : () async {
                    await coach.start();
                    if (context.mounted && coach.session != null) {
                      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SpeakingArenaScreen()));
                    }
                  },
            child: Text(coach.busy ? 'Starting…' : 'Start speaking'),
          ),
        ],
      ),
    );
  }
}
