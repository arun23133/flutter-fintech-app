import 'package:flutter/material.dart';
import '../services/formatters.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'transaction_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onSend;
  final VoidCallback onCards;
  final VoidCallback onAnalytics;
  final VoidCallback onWallet;
  const HomeScreen({super.key, required this.state, required this.onSend,
      required this.onCards, required this.onAnalytics, required this.onWallet});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final recent = state.transactions.take(5).toList();
          final hide = state.settings.hideBalance;
          return ListView(children: [
            const DemoBanner(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppTheme.primary, Color(0xFF1E40AF)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Expanded(child: Text('Main Wallet balance',
                        style: TextStyle(color: Colors.white70))),
                    IconButton(
                      tooltip: hide ? 'Show balance' : 'Hide balance',
                      icon: Icon(hide ? Icons.visibility_off : Icons.visibility,
                          color: Colors.white70, size: 20),
                      onPressed: () => state.updateSettings(
                          state.settings.copyWith(hideBalance: !hide)),
                    ),
                  ]),
                  Text(hide ? '₹ ••••••' : formatINR(state.wallet.balance),
                      style: const TextStyle(color: Colors.white, fontSize: 32,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Demo balance — no real money',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 16),
                  Row(children: [
                    _MiniStat(label: 'Money in', value: hide ? '•••' : formatINR(state.moneyIn)),
                    const SizedBox(width: 24),
                    _MiniStat(label: 'Money out', value: hide ? '•••' : formatINR(state.moneyOut)),
                  ]),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                _QuickAction(icon: Icons.send, label: 'Send', onTap: onSend),
                _QuickAction(icon: Icons.account_balance_wallet, label: 'Wallet', onTap: onWallet),
                _QuickAction(icon: Icons.credit_card, label: 'Cards', onTap: onCards),
                _QuickAction(icon: Icons.bar_chart, label: 'Analytics', onTap: onAnalytics),
              ]),
            ),
            SectionHeader(title: 'Recent transactions', actionLabel: 'See all', onAction: onWallet),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: [
                for (final t in recent)
                  TransactionTile(transaction: t, onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => TransactionDetailScreen(transaction: t)))),
              ]),
            ),
            const SizedBox(height: 24),
          ]);
        },
      );
}

class _MiniStat extends StatelessWidget {
  final String label; final String value;
  const _MiniStat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ]);
}

class _QuickAction extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(children: [
              CircleAvatar(backgroundColor: AppTheme.primary.withOpacity(0.12),
                  child: Icon(icon, color: AppTheme.primary)),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      );
}
