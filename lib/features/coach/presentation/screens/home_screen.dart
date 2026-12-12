import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/coach_provider.dart';
import 'learn_screens.dart';
import 'session_history_screen.dart';
import 'speaking_arena_screen.dart';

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
      final coach = context.read<CoachProvider>();
      coach.loadHistory();
      coach.loadChapters();
    });
  }

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<CoachProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const Text('AI English Coach'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SessionHistoryScreen())),
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              final navigator = Navigator.of(context);
              await context.read<CoachProvider>().api.storage.clear();
              navigator.pushNamedAndRemoveUntil('/login', (_) => false);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Answer the coach, then ask your own questions. Talk with a friend stays open.', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          DropdownButton<String>(
            value: coach.personality,
            dropdownColor: const Color(0xFF0F172A),
            items: const [
              DropdownMenuItem(value: 'FRIENDLY_TUTOR', child: Text('Friendly tutor')),
              DropdownMenuItem(value: 'PROFESSIONAL_COACH', child: Text('Professional coach')),
              DropdownMenuItem(value: 'DAILY_PARTNER', child: Text('Daily partner')),
              DropdownMenuItem(value: 'INTERVIEWER', child: Text('Interviewer')),
              DropdownMenuItem(value: 'BUSINESS_TRAINER', child: Text('Business trainer')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => coach.personality = value);
            },
          ),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(label: const Text('Challenge'), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChallengeScreen()))),
              ActionChip(label: const Text('Interview'), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InterviewScreen()))),
              ActionChip(label: const Text('Words'), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VocabularyScreen()))),
              ActionChip(label: const Text('Progress'), onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProgressScreen()))),
            ],
          ),
          if (coach.error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(coach.error!, style: const TextStyle(color: Colors.redAccent))),
          const SizedBox(height: 16),
          ...coach.chapters.map((chapter) {
            final lessons = (chapter['lessons'] as List<dynamic>? ?? []);
            final unlocked = chapter['unlocked'] == true;
            return Card(
              color: const Color(0xFF0F172A),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(chapter['title']?.toString() ?? '', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(unlocked ? (chapter['description']?.toString() ?? '') : 'Locked until the previous chapter is finished.', style: const TextStyle(color: Colors.white60)),
                    const SizedBox(height: 8),
                    ...lessons.map((raw) {
                      final lesson = Map<String, dynamic>.from(raw as Map);
                      final open = lesson['unlocked'] == true;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(lesson['title']?.toString() ?? '', style: TextStyle(color: open ? Colors.white : Colors.white38)),
                        subtitle: Text(
                          open
                              ? '${lesson['lessonMode']} · ${lesson['completed'] == true ? 'Done ${lesson['bestFluency'] ?? 0}' : 'Open'}'
                              : 'Locked',
                          style: const TextStyle(color: Colors.white38),
                        ),
                        onTap: !open || coach.busy
                            ? null
                            : () async {
                                await coach.startLesson(lesson['lessonId'] as int);
                                if (context.mounted && coach.session != null) {
                                  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SpeakingArenaScreen()));
                                }
                              },
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
