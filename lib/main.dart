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
  final navigatorKey = GlobalKey<NavigatorState>();
  final storage = TokenStorage();
  final api = ApiClient(
    storage,
    onUnauthorized: () {
      navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (_) => false);
    },
  );
  final auth = AuthRepository(api);
  runApp(EnglishCoachApp(auth: auth, api: api, navigatorKey: navigatorKey));
}

class EnglishCoachApp extends StatelessWidget {
  const EnglishCoachApp({
    super.key,
    required this.auth,
    required this.api,
    required this.navigatorKey,
  });

  final AuthRepository auth;
  final ApiClient api;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CoachProvider(EnglishCoachRepository(api), api),
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'AI English Coach',
        theme: ThemeData(brightness: Brightness.dark, colorSchemeSeed: const Color(0xFF34D399)),
        home: _SessionGate(auth: auth, storage: api.storage),
        routes: {
          '/login': (_) => LoginScreen(auth: auth),
          '/home': (_) => const HomeScreen(),
          '/admin': (_) => const AdminScreen(),
        },
      ),
    );
  }
}

class _SessionGate extends StatefulWidget {
  const _SessionGate({required this.auth, required this.storage});

  final AuthRepository auth;
  final TokenStorage storage;

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  String? _targetRoute;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final token = await widget.storage.read();
    final role = await widget.storage.readRole();
    if (!mounted) return;
    if (token == null || token.isEmpty) {
      setState(() => _targetRoute = '/login');
    } else if (role == 'ADMIN') {
      setState(() => _targetRoute = '/admin');
    } else {
      setState(() => _targetRoute = '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_targetRoute == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF020617),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_targetRoute == '/home') return const HomeScreen();
    if (_targetRoute == '/admin') return const AdminScreen();
    return LoginScreen(auth: widget.auth);
  }
}
