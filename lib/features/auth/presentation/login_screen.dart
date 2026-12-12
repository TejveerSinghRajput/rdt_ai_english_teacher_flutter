import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../coach/presentation/screens/admin_screen.dart';
import '../data/auth_repository.dart';
import 'forgot_password_screen.dart';
import 'otp_verify_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final AuthRepository auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  bool busy = false;
  bool creating = false;
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  Future<void> _login({bool admin = false}) async {
    setState(() { busy = true; error = null; });
    try {
      final role = await widget.auth.login(email.text.trim(), password.text);
      if (!mounted) return;
      if (admin && role != 'ADMIN') {
        await widget.auth.logout();
        setState(() => error = 'This sign-in is only for the English coach admin.');
        return;
      }
      if (admin) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AdminScreen()));
      } else {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } on DioException catch (err) {
      setState(() => error = err.response?.data is Map ? err.response?.data['message']?.toString() : 'Could not sign in');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _register() async {
    setState(() { busy = true; error = null; });
    try {
      await widget.auth.sendRegistrationOtp(email.text.trim(), name.text.trim(), password.text);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OtpVerifyScreen(auth: widget.auth, email: email.text.trim()),
      ));
    } on DioException catch (err) {
      setState(() => error = err.response?.data is Map ? err.response?.data['message']?.toString() : 'Could not send the code');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text('AI English Coach', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(creating ? 'Create an English Coach account. We email a 6-digit code.' : 'Sign in with your English Coach account.', style: const TextStyle(color: Colors.white60)),
            const SizedBox(height: 24),
            if (creating) TextField(controller: name, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Name')),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Email'),
              onChanged: (_) => setState(() {}),
            ),
            TextField(controller: password, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Password')),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: Colors.redAccent))),
            const SizedBox(height: 16),
            if (!creating) ...[
              FilledButton(onPressed: busy ? null : () => _login(), child: Text(busy ? 'Please wait' : 'Sign in')),
              TextButton(onPressed: busy ? null : () => _login(admin: true), child: const Text('Admin sign in')),
              TextButton(onPressed: busy ? null : () => setState(() { creating = true; error = null; }), child: const Text('Create account')),
            ],
            if (creating) ...[
              FilledButton(onPressed: busy ? null : _register, child: Text(busy ? 'Please wait' : 'Email me a code')),
              TextButton(onPressed: busy ? null : () => setState(() { creating = false; error = null; }), child: const Text('Back to sign in')),
            ],
            TextButton(
              onPressed: busy || email.text.trim().isEmpty
                  ? null
                  : () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ForgotPasswordScreen(auth: widget.auth, email: email.text.trim()),
                      )),
              child: const Text('Forgot password'),
            ),
          ],
        ),
      ),
    );
  }
}
