import 'package:flutter/material.dart';

class StatePanel extends StatelessWidget {
  final IconData icon;
  final String title, message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const StatePanel({super.key, required this.icon, required this.title, required this.message, this.actionLabel, this.onAction});
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 44, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 12), Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8), Text(message, textAlign: TextAlign.center),
      if (onAction != null) ...[const SizedBox(height: 16), FilledButton(onPressed: onAction, child: Text(actionLabel ?? 'Retry'))],
    ])));
}
