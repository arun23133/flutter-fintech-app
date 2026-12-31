import 'package:flutter/material.dart';
import '../data/demo_data.dart';
import '../models/models.dart';
import '../services/formatters.dart';
import '../services/validators.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';

/// Front-end only send flow. Validates with [Validators], confirms in a
/// dialog, then records the demo payment in [AppState] so balance,
/// wallet, analytics and notifications all update together.
/// No money moves — there is no backend or payment provider.
class SendScreen extends StatefulWidget {
  final AppState state;
  const SendScreen({super.key, required this.state});
  @override
  State<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends State<SendScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  Contact? _selected;
  String? _contactError;
  bool _sending = false;
  bool _reviewing = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _review() async {
    if (_reviewing || _sending) return; // double-tap must not stack dialogs
    _reviewing = true;
    try {
      await _reviewInner();
    } finally {
      _reviewing = false;
    }
  }

  Future<void> _reviewInner() async {
    setState(() => _contactError = _selected == null ? 'Choose a contact first.' : null);
    if (!(_formKey.currentState?.validate() ?? false) || _selected == null) return;
    final amount = parseAmount(_amountController.text)!;
    final contact = _selected!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Review demo payment'),
        content: Text('Send ${formatINR(amount)} to ${contact.name} (${contact.handle})?'
            '${_noteController.text.trim().isEmpty ? '' : '\nNote: ${_noteController.text.trim()}'}'
            '\n\nThis is a demo — no money will move.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirm demo')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _sending = true);
    final error = await widget.state.sendPayment(
        contact: contact, amount: amount, note: _noteController.text);
    if (!mounted) return;
    setState(() => _sending = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error ??
            'Demo payment recorded. Balance and history updated. No money moved.')));
    if (error == null) {
      _amountController.clear();
      _noteController.clear();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) => Form(
          key: _formKey,
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            const DemoBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text('Available demo balance: ${formatINR(widget.state.wallet.balance)}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            const SectionHeader(title: 'Send to'),
            SizedBox(
              height: 92,
              child: ListView(scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                for (final contact in DemoData.contacts)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Semantics(
                      button: true,
                      selected: _selected == contact,
                      label: 'Send to ${contact.name}',
                      child: InkWell(
                      onTap: () => setState(() { _selected = contact; _contactError = null; }),
                      child: Column(children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: _selected == contact
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.shade300,
                          child: Text(contact.initials,
                              style: TextStyle(
                                  color: _selected == contact ? Colors.white : Colors.black87,
                                  fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 6),
                        Text(contact.name.split(' ').first, style: const TextStyle(fontSize: 12)),
                      ]),
                      ),
                    ),
                  ),
              ]),
            ),
            if (_contactError != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(_contactError!, style: const TextStyle(color: Colors.red)),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Amount (₹)', hintText: 'e.g. 500', prefixText: '₹ '),
                  validator: (value) => Validators.amount(value,
                      availableBalance: widget.state.wallet.balance),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, children: [
                  for (final quick in [100, 500, 1000, 5000])
                    ActionChip(
                      label: Text(formatINR(quick.toDouble())),
                      onPressed: () => _amountController.text = '$quick',
                    ),
                ]),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteController,
                  maxLength: 80,
                  decoration: const InputDecoration(labelText: 'Note (optional)'),
                  validator: (value) => Validators.note(value),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _sending ? null : _review,
                  child: _sending
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Review payment'),
                ),
              ]),
            ),
          ]),
        ),
      );
}
