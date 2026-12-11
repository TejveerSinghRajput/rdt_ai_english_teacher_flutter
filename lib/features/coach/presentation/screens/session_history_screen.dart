import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/coach_provider.dart';
import 'speaking_arena_screen.dart';

class SessionHistoryScreen extends StatelessWidget {
  const SessionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final coach = context.watch<CoachProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(title: const Text('Session history')),
      body: ListView(
        children: coach.history.map((item) {
          return ListTile(
            title: Text(item.scenario, style: const TextStyle(color: Colors.white)),
            subtitle: Text('${item.status ?? ''} ${item.overallFluencyScore ?? ''}', style: const TextStyle(color: Colors.white60)),
            trailing: item.status == 'ACTIVE'
                ? TextButton(
                    onPressed: () async {
                      await coach.continueSession(item);
                      if (context.mounted) {
                        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SpeakingArenaScreen()));
                      }
                    },
                    child: const Text('Continue'),
                  )
                : null,
            onTap: () async {
              await coach.openReview(item.sessionId);
              if (context.mounted) {
                await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SpeakingArenaScreen()));
              }
            },
          );
        }).toList(),
      ),
    );
  }
}
