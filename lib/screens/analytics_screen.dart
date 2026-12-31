import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../services/formatters.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AnalyticsScreen extends StatelessWidget {
  final AppState state;
  const AnalyticsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final byCategory = state.spendByCategory();
          final maxCategory =
              byCategory.values.isEmpty ? 1.0 : byCategory.values.reduce((a, b) => a > b ? a : b);
          final maxDay = DemoData.weeklySpend.reduce((a, b) => a > b ? a : b);
          const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
          final savingsRate = state.moneyIn <= 0
              ? 0.0
              : ((state.moneyIn - state.moneyOut) / state.moneyIn).clamp(0.0, 1.0);
          final topCategory = byCategory.isEmpty ? null : byCategory.entries.first;

          return ListView(children: [
            const DemoBanner(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: _InsightCard(
                    title: 'Savings rate (demo)',
                    value: '${(savingsRate * 100).round()}%',
                    subtitle: 'of money in, kept')),
                const SizedBox(width: 12),
                Expanded(child: _InsightCard(
                    title: 'Top spend (demo)',
                    value: topCategory?.key ?? '—',
                    subtitle: topCategory == null ? '' : formatINR(topCategory.value))),
              ]),
            ),
            const SectionHeader(title: 'Weekly spend (demo)'),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 170,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    for (var i = 0; i < DemoData.weeklySpend.length; i++)
                      Expanded(
                        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                          Text(formatINR(DemoData.weeklySpend[i]),
                              style: const TextStyle(fontSize: 9, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Container(
                            height: 110 * DemoData.weeklySpend[i] / maxDay,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.primary,
                              borderRadius:
                                  const BorderRadius.vertical(top: Radius.circular(6)),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(days[i], style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ]),
                      ),
                  ]),
                ),
              ),
            ),
            const SectionHeader(title: 'Income vs expense by month (demo)'),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  for (var i = 0; i < DemoData.monthLabels.length; i++) ...[
                    Row(children: [
                      SizedBox(width: 36, child: Text(DemoData.monthLabels[i])),
                      Expanded(child: Text(
                          'In ${formatINR(DemoData.monthlyIncome[i])} · '
                          'Out ${formatINR(DemoData.monthlyExpense[i])}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey))),
                      Text(formatINR(DemoData.monthlyIncome[i] - DemoData.monthlyExpense[i],
                              showSign: true),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 10),
                  ],
                ]),
              ),
            ),
            const SectionHeader(title: 'Spend by category (demo)'),
            if (byCategory.isEmpty)
              const EmptyState(icon: Icons.pie_chart_outline,
                  title: 'No spending yet', message: 'Category breakdown will appear here.')
            else
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    for (final entry in byCategory.entries) ...[
                      Row(children: [
                        Expanded(child: Text(entry.key)),
                        Text(formatINR(entry.value),
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ]),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: entry.value / maxCategory,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                        color: AppTheme.accent,
                        backgroundColor: Colors.grey.shade200,
                      ),
                      const SizedBox(height: 14),
                    ],
                  ]),
                ),
              ),
            const SizedBox(height: 24),
          ]);
        },
      );
}

class _InsightCard extends StatelessWidget {
  final String title; final String value; final String subtitle;
  const _InsightCard({required this.title, required this.value, required this.subtitle});
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
        ),
      );
}
