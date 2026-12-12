import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/english_coach_repository.dart';
import '../providers/coach_provider.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  Map<String, dynamic>? stats;
  List<Map<String, dynamic>> sessions = [];
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final EnglishCoachRepository repository = context.read<CoachProvider>().repository;
    try {
      final loadedStats = await repository.adminStats();
      final loadedSessions = await repository.adminSessions();
      if (!mounted) return;
      setState(() {
        stats = loadedStats;
        sessions = loadedSessions;
        error = null;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => error = err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        title: const Text('Coach admin'),
        actions: [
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
          if (error != null) Text(error!, style: const TextStyle(color: Colors.redAccent)),
          if (stats != null)
            Text(
              'Sessions ${stats!['sessions']} · completed ${stats!['completedSessions']} · learners ${stats!['learners']} · fluency ${stats!['averageFluency']}',
              style: const TextStyle(color: Colors.white),
            ),
          const SizedBox(height: 12),
          ...sessions.map((session) => ListTile(
                title: Text(session['email']?.toString() ?? 'Learner', style: const TextStyle(color: Colors.white)),
                subtitle: Text('${session['scenario']} · ${session['status']}', style: const TextStyle(color: Colors.white60)),
              )),
        ],
      ),
    );
  }
}
