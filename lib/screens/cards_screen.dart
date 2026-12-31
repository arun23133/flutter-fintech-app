import 'package:flutter/material.dart';
import '../services/formatters.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class CardsScreen extends StatelessWidget {
  final AppState state;
  const CardsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final cards = state.cards;
          return ListView(children: [
            const DemoBanner(),
            const SectionHeader(title: 'Your cards (demo)'),
            for (var i = 0; i < cards.length; i++) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: cards[i].isFrozen
                        ? [Colors.grey.shade600, Colors.grey.shade800]
                        : [AppTheme.primary, const Color(0xFF0F2A6B)]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(cards[i].network,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      if (cards[i].isFrozen)
                        const Chip(label: Text('Frozen', style: TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact),
                    ]),
                    const SizedBox(height: 28),
                    Text('••••  ••••  ••••  ${cards[i].last4}',
                        style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 1.5)),
                    const SizedBox(height: 16),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(cards[i].holder, style: const TextStyle(color: Colors.white70)),
                      Text('Expires ${cards[i].expiry}',
                          style: const TextStyle(color: Colors.white70)),
                    ]),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(
                        'Spent ${formatINR(cards[i].spentThisMonth)} of '
                        '${formatINR(cards[i].monthlyLimit)} this month')),
                    Text('${(cards[i].limitFraction * 100).round()}%',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: cards[i].limitFraction,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    color: cards[i].limitFraction > 0.8 ? AppTheme.danger : AppTheme.accent,
                  ),
                  Row(children: [
                    const Expanded(child: Text('Monthly limit')),
                    Text(formatINR(cards[i].monthlyLimit)),
                  ]),
                  Slider(
                    value: cards[i].monthlyLimit.clamp(5000, 100000).toDouble(),
                    min: 5000,
                    max: 100000,
                    divisions: 19,
                    label: formatINR(cards[i].monthlyLimit),
                    onChanged: (value) => state.setCardLimit(i, value),
                  ),
                  Row(children: [
                    const Expanded(child: Text('Freeze card')),
                    Switch(
                      value: cards[i].isFrozen,
                      onChanged: (value) => state.toggleCardFrozen(i, value),
                    ),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                  'Card numbers above are fictional demo values. Never enter a real card number into a demo app.',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
            const SizedBox(height: 24),
          ]);
        },
      );
}
