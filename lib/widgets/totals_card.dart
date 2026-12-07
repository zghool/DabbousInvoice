import 'package:flutter/material.dart';

import '../utils/formatters.dart';

class TotalsCard extends StatelessWidget {
  const TotalsCard({super.key, required this.parts, required this.labor, required this.taxPercent});
  final double parts;
  final double labor;
  final double taxPercent;

  @override
  Widget build(BuildContext context) {
    final subtotal = parts + labor;
    final tax = subtotal * taxPercent / 100;
    final color = Theme.of(context).colorScheme.primary;
    return Card(color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: .45), child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(children: [
        _line('Parts subtotal', parts),
        _line('Labor', labor),
        _line('Tax (${taxPercent.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '')}%)', tax),
        const Divider(height: 22),
        Row(children: [Expanded(child: Text('Grand total', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))), Text(money(subtotal + tax), style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w800))]),
      ]),
    ));
  }

  Widget _line(String title, double value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [Expanded(child: Text(title)), Text(money(value), style: const TextStyle(fontWeight: FontWeight.w600))]),
      );
}
