import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class TransactionDetailScreen extends StatelessWidget {
  final Transaction transaction;
  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final income = t.isIncome;
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction details')),
      body: ListView(children: [
        const DemoBanner(),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: (income ? AppTheme.success : AppTheme.danger).withOpacity(0.12),
              child: Icon(income ? Icons.arrow_downward : Icons.arrow_upward,
                  color: income ? AppTheme.success : AppTheme.danger, size: 28),
            ),
            const SizedBox(height: 14),
            Text(formatINR(t.amount, showSign: true),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: income ? AppTheme.success : AppTheme.danger)),
            const SizedBox(height: 4),
            Text(t.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Chip(label: Text('${t.status} · demo')),
          ]),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: [
            _row('Category', t.category),
            _row('Type', t.type.name),
            _row('Date', formatDate(t.date)),
            _row('Reference', t.reference ?? t.id.toUpperCase()),
            if (t.note != null && t.note!.isNotEmpty) _row('Note', t.note!),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.share_outlined),
            label: const Text('Share receipt (demo)'),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Receipt sharing is not part of this demo.'))),
          ),
        ),
      ]),
    );
  }

  Widget _row(String label, String value) => ListTile(
        title: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      );
}
