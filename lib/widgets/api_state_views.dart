import 'package:flutter/material.dart';

import '../theme/season_palette.dart';

/// "Loading books..." with a spinner.
class ApiLoadingView extends StatelessWidget {
  const ApiLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 14),
          Text('Loading books...', style: TextStyle(color: context.palette.coffee)),
        ],
      )),
    );
  }
}

/// Error or empty state: icon, text and one button (Retry / Clear filters).
class ApiMessageView extends StatelessWidget {
  const ApiMessageView({
    super.key,
    required this.icon,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
    this.details,
  });

  final IconData icon;
  final String message;
  final String? details;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 60, color: p.terracotta),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (details != null) ...[
              const SizedBox(height: 8),
              Text(
                details!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: p.coffee),
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onPressed, child: Text(buttonLabel)),
          ],
        ),
      ),
    );
  }
}
