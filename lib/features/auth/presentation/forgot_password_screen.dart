import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../data/auth_repository.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.auth, required this.email});

  final AuthRepository auth;
  final String email;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final otp = TextEditingController();
  final password = TextEditingController();
  bool codeSent = false;
  bool busy = false;
  String? error;
  String? info;

  @override
  void dispose() {
    otp.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() { busy = true; error = null; });
    try {
      await widget.auth.sendPasswordReset(widget.email);
      setState(() { codeSent = true; info = 'Reset code sent to ${widget.email}'; });
    } on DioException catch (err) {
      setState(() => error = err.response?.data is Map ? err.response?.data['message']?.toString() : 'Could not send the code');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _confirm() async {
    setState(() { busy = true; error = null; });
    try {
      await widget.auth.confirmPasswordReset(widget.email, otp.text.trim(), password.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password updated. Sign in.')));
        Navigator.of(context).pop();
      }
    } on DioException catch (err) {
      setState(() => error = err.response?.data is Map ? err.response?.data['message']?.toString() : 'Could not update the password');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(title: const Text('Forgot password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.email, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            const Text('Password needs 8 to 72 characters, upper and lower case, a number, and a symbol.', style: TextStyle(color: Colors.white38, fontSize: 12)),
            if (!codeSent) FilledButton(onPressed: busy ? null : _send, child: const Text('Email reset code')),
            if (codeSent) ...[
              TextField(controller: otp, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: '6-digit code')),
              TextField(controller: password, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'New password')),
              const SizedBox(height: 12),
              FilledButton(onPressed: busy ? null : _confirm, child: const Text('Update password')),
            ],
            if (info != null) Text(info!, style: const TextStyle(color: Color(0xFF34D399))),
            if (error != null) Text(error!, style: const TextStyle(color: Colors.redAccent)),
          ],
        ),
      ),
    );
  }
}
