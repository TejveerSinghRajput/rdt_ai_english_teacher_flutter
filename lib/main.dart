import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/coach/data/repositories/english_coach_repository.dart';
import 'features/coach/presentation/providers/coach_provider.dart';
import 'features/coach/presentation/screens/admin_screen.dart';
import 'features/coach/presentation/screens/home_screen.dart';

void main() {
  final storage = TokenStorage();
  final api = ApiClient(storage);
  final auth = AuthRepository(api);
  runApp(EnglishCoachApp(auth: auth, api: api));
}

class EnglishCoachApp extends StatelessWidget {
  const EnglishCoachApp({super.key, required this.auth, required this.api});

  final AuthRepository auth;
  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CoachProvider(EnglishCoachRepository(api), api),
      child: MaterialApp(
        title: 'AI English Coach',
        theme: ThemeData(brightness: Brightness.dark, colorSchemeSeed: const Color(0xFF34D399)),
        routes: {
          '/': (_) => LoginScreen(auth: auth),
          '/home': (_) => const HomeScreen(),
          '/admin': (_) => const AdminScreen(),
        },
      ),
    );
  }
}
