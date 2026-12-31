import 'package:flutter/foundation.dart';

import '../data/demo_data.dart';
import '../models/models.dart';
import '../services/payment_service.dart';

/// Single source of truth for the demo app.
///
/// State management choice: Flutter's built-in [ChangeNotifier] +
/// `ListenableBuilder`, so the project needs no third-party packages.
/// Screens receive the [AppState] instance from the shell and rebuild
/// only when it notifies. To migrate to Provider/Riverpod later, wrap
/// this same class — the API (methods below) does not change.
///
/// All data is fictional demo data. Nothing is persisted or sent
/// anywhere; restarting the app resets to [DemoData].
class AppState extends ChangeNotifier {
  AppState({PaymentService? paymentService})
      : _paymentService = paymentService ?? const DemoPaymentService();

  final PaymentService _paymentService;

  Wallet _wallet = DemoData.wallet;
  final List<Transaction> _transactions = List.of(DemoData.transactions);
  List<PaymentCard> _cards = List.of(DemoData.cards);
  List<AppNotification> _notifications = List.of(DemoData.notifications);
  UserProfile _profile = DemoData.profile;
  AppSettings _settings = const AppSettings();
  int _sequence = 100;

  Wallet get wallet => _wallet;
  /// Newest first, always — screens must never show the oldest five as
  /// "recent" just because the seed data is chronological.
  List<Transaction> get transactions {
    final sorted = List.of(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(sorted);
  }
  List<PaymentCard> get cards => List.unmodifiable(_cards);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  UserProfile get profile => _profile;
  AppSettings get settings => _settings;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  double get moneyIn =>
      _transactions.where((t) => t.amount > 0).fold(0.0, (s, t) => s + t.amount);
  double get moneyOut =>
      _transactions.where((t) => t.amount < 0).fold(0.0, (s, t) => s + t.amount.abs());

  Map<String, double> spendByCategory() {
    final totals = <String, double>{};
    for (final t in _transactions.where((t) => t.amount < 0)) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount.abs();
    }
    final sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  /// Sends a demo payment: validates through the payment service, then
  /// updates balance, history and notifications together so every
  /// screen stays consistent. Returns an error message, or null.
  bool _paymentInFlight = false;

  Future<String?> sendPayment({
    required Contact contact,
    required double amount,
    String? note,
  }) async {
    // One payment at a time: two concurrent sends must not both pass the
    // balance check against the same pre-payment balance.
    if (_paymentInFlight) return 'A demo payment is already processing.';
    _paymentInFlight = true;
    try {
      final result = await _paymentService.send(
        contact: contact,
        amount: amount,
        availableBalance: _wallet.balance,
      );
      if (!result.success) return result.error;
      if (amount > _wallet.balance) {
        return 'Amount is more than the demo wallet balance.';
      }

      _wallet = _wallet.copyWith(balance: _wallet.balance - amount);
      _transactions.insert(
        0,
        Transaction(
          id: 't${_sequence++}',
          title: 'Sent to ${contact.name.split(' ').first}',
          category: 'Transfer',
          amount: -amount,
          date: DateTime.now(),
          type: TransactionType.transfer,
          note: (note == null || note.trim().isEmpty) ? null : note.trim(),
          reference: result.reference,
        ),
      );
      if (_settings.notificationsEnabled) {
        _notifications = [
          AppNotification(
            id: 'n${_sequence++}',
            title: 'Demo payment sent',
            body: 'You sent money to ${contact.name}. No real money moved.',
            date: DateTime.now(),
            kind: NotificationKind.payment,
          ),
          ..._notifications,
        ];
      }
      notifyListeners();
      return null;
    } finally {
      _paymentInFlight = false;
    }
  }

  void toggleCardFrozen(int index, bool frozen) {
    if (index < 0 || index >= _cards.length) return;
    _cards = [
      for (var i = 0; i < _cards.length; i++)
        i == index ? _cards[i].copyWith(isFrozen: frozen) : _cards[i],
    ];
    notifyListeners();
  }

  void setCardLimit(int index, double limit) {
    if (index < 0 || index >= _cards.length || !limit.isFinite) return;
    limit = limit.clamp(5000, 100000).toDouble();
    _cards = [
      for (var i = 0; i < _cards.length; i++)
        i == index ? _cards[i].copyWith(monthlyLimit: limit) : _cards[i],
    ];
    notifyListeners();
  }

  void markNotificationRead(String id) {
    _notifications = [
      for (final n in _notifications) n.id == id ? n.copyWith(isRead: true) : n,
    ];
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications = [for (final n in _notifications) n.copyWith(isRead: true)];
    notifyListeners();
  }

  void updateProfile(UserProfile profile) {
    _profile = profile;
    notifyListeners();
  }

  void updateSettings(AppSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  /// Restores the original demo data (used by Settings → Reset demo).
  void resetDemoData() {
    _wallet = DemoData.wallet;
    _transactions
      ..clear()
      ..addAll(DemoData.transactions);
    _cards = List.of(DemoData.cards);
    _notifications = List.of(DemoData.notifications);
    _profile = DemoData.profile;
    // Appearance/privacy settings are the user's choice, not demo data:
    // resetting the demo must not silently turn dark mode / hide-balance off.
    notifyListeners();
  }
}
