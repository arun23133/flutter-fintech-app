import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: AppTheme.accent.withOpacity(0.15),
        child: const Text('Demo data — no real money or account is connected.',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      );
}

class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  const TransactionTile({super.key, required this.transaction, this.onTap});
  @override
  Widget build(BuildContext context) {
    final income = transaction.isIncome;
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: (income ? AppTheme.success : AppTheme.danger).withOpacity(0.12),
        child: Icon(income ? Icons.arrow_downward : Icons.arrow_upward,
            color: income ? AppTheme.success : AppTheme.danger, size: 18),
      ),
      title: Text(transaction.title),
      subtitle: Text('${transaction.category} \u00B7 ${formatDate(transaction.date)}'),
      trailing: Text(formatINR(transaction.amount, showSign: true),
          style: TextStyle(fontWeight: FontWeight.bold,
              color: income ? AppTheme.success : AppTheme.danger)),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Row(children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
          if (actionLabel != null) TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ]),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const EmptyState({super.key, required this.icon, required this.title, required this.message});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(children: [
          Icon(icon, size: 44, color: Colors.grey),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(message, textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey)),
        ]),
      );
}
