import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../data/auth_repository.dart';

class OtpVerifyScreen extends StatefulWidget {
  const OtpVerifyScreen({super.key, required this.auth, required this.email});

  final AuthRepository auth;
  final String email;

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final otp = TextEditingController();
  String? error;
  bool busy = false;

  @override
  void dispose() {
    otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() { busy = true; error = null; });
    try {
      await widget.auth.verifyRegistrationOtp(widget.email, otp.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account ready. Sign in.')));
        Navigator.of(context).pop();
      }
    } on DioException catch (err) {
      setState(() => error = err.response?.data is Map ? err.response?.data['message']?.toString() : 'That code was not accepted');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(title: const Text('Verify email')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enter the 6-digit code sent to ${widget.email}', style: const TextStyle(color: Colors.white70)),
            TextField(controller: otp, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Code')),
            if (error != null) Text(error!, style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 16),
            FilledButton(onPressed: busy ? null : _verify, child: const Text('Verify')),
          ],
        ),
      ),
    );
  }
}
