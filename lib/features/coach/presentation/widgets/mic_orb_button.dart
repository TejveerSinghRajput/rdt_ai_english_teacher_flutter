import 'package:flutter/material.dart';

class MicOrbButton extends StatelessWidget {
  const MicOrbButton({super.key, required this.recording, required this.busy, required this.onPressed});

  final bool recording;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: busy ? null : onPressed,
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: recording ? Colors.redAccent : const Color(0xFF34D399),
        ),
        alignment: Alignment.center,
        child: Icon(recording ? Icons.stop : Icons.mic, color: const Color(0xFF0F172A), size: 36),
      ),
    );
  }
}
