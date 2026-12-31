import 'package:flutter_fintech_app/data/demo_data.dart';
import 'package:flutter_fintech_app/services/payment_service.dart';
import 'package:flutter_fintech_app/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('demo payment updates balance, history and notifications', () async {
    final state = AppState(
        paymentService: const DemoPaymentService(simulatedDelay: Duration.zero));
    final before = state.wallet.balance;
    final error = await state.sendPayment(
        contact: DemoData.contacts.first, amount: 500, note: 'Test');
    expect(error, isNull);
    expect(state.wallet.balance, before - 500);
    expect(state.transactions.first.amount, -500);
    expect(state.unreadCount, greaterThan(0));
  });

  test('over-balance payment is rejected without side effects', () async {
    final state = AppState(
        paymentService: const DemoPaymentService(simulatedDelay: Duration.zero));
    final before = state.wallet.balance;
    final count = state.transactions.length;
    final error = await state.sendPayment(
        contact: DemoData.contacts.first, amount: before + 1);
    expect(error, isNotNull);
    expect(state.wallet.balance, before);
    expect(state.transactions.length, count);
  });

  test('reset restores demo data', () async {
    final state = AppState(
        paymentService: const DemoPaymentService(simulatedDelay: Duration.zero));
    await state.sendPayment(contact: DemoData.contacts.first, amount: 100);
    state.resetDemoData();
    expect(state.wallet.balance, DemoData.wallet.balance);
    expect(state.transactions.length, DemoData.transactions.length);
  });

  test('transactions are newest first and carry a reference', () async {
    final state = AppState(
        paymentService: const DemoPaymentService(simulatedDelay: Duration.zero));
    expect(state.transactions.first.title, 'Cashback'); // 22 Dec, not 1 Dec
    await state.sendPayment(contact: DemoData.contacts.first, amount: 100);
    expect(state.transactions.first.reference, startsWith('DEMO'));
  });

  test('concurrent payments cannot both spend the same balance', () async {
    final state = AppState(
        paymentService: const DemoPaymentService(
            simulatedDelay: Duration(milliseconds: 50)));
    final results = await Future.wait([
      state.sendPayment(contact: DemoData.contacts.first, amount: 20000),
      state.sendPayment(contact: DemoData.contacts.first, amount: 20000),
    ]);
    expect(results.where((r) => r == null).length, 1);
    expect(state.wallet.balance, greaterThanOrEqualTo(0));
  });

  test('NaN payment and out-of-range card edits are rejected safely', () async {
    final state = AppState(
        paymentService: const DemoPaymentService(simulatedDelay: Duration.zero));
    final before = state.wallet.balance;
    expect(await state.sendPayment(
        contact: DemoData.contacts.first, amount: double.nan), isNotNull);
    expect(state.wallet.balance, before);
    state.toggleCardFrozen(99, true); // must not throw
    state.setCardLimit(0, double.nan);
    expect(state.cards.first.monthlyLimit, 50000);
    state.setCardLimit(0, 1);
    expect(state.cards.first.monthlyLimit, 5000); // clamped to slider range
  });
}
