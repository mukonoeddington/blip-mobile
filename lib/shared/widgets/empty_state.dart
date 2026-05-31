import 'package:flutter/material.dart';

import '../theme/blip_theme.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({required this.title, this.message, super.key});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: BlipColors.secondaryText),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
