import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/formatters.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import 'transaction_detail_screen.dart';

class WalletScreen extends StatefulWidget {
  final AppState state;
  const WalletScreen({super.key, required this.state});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  String _filter = 'All';
  String _query = '';
  static const _filters = ['All', 'Income', 'Expense', 'Transfer'];

  List<Transaction> _visible(AppState state) => state.transactions.where((t) {
        final matchesFilter = switch (_filter) {
          'Income' => t.type == TransactionType.income,
          'Expense' => t.type == TransactionType.expense,
          'Transfer' => t.type == TransactionType.transfer,
          _ => true,
        };
        final q = _query.trim().toLowerCase();
        final matchesQuery = q.isEmpty ||
            t.title.toLowerCase().contains(q) ||
            t.category.toLowerCase().contains(q);
        return matchesFilter && matchesQuery;
      }).toList();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final state = widget.state;
          final visible = _visible(state);
          return ListView(children: [
            const DemoBanner(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: _SummaryCard(title: 'Money in (demo)',
                    value: state.settings.hideBalance ? '•••' : formatINR(state.moneyIn))),
                const SizedBox(width: 12),
                Expanded(child: _SummaryCard(title: 'Money out (demo)',
                    value: state.settings.hideBalance ? '•••' : formatINR(state.moneyOut))),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SearchBar(
                hintText: 'Search transactions or categories',
                leading: const Icon(Icons.search),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                for (final f in _filters)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(label: Text(f), selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f)),
                  ),
              ]),
            ),
            SectionHeader(title: 'Transactions (${visible.length})'),
            if (visible.isEmpty)
              const EmptyState(icon: Icons.receipt_long_outlined,
                  title: 'No transactions found',
                  message: 'Try a different search or filter.')
            else
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(children: [
                  for (final t in visible)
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

class _SummaryCard extends StatelessWidget {
  final String title; final String value;
  const _SummaryCard({required this.title, required this.value});
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
        ),
      );
}
