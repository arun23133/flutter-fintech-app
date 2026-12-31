import '../models/models.dart';
import 'formatters.dart';

class PaymentResult {
  final bool success;
  final String? error;
  final String? reference;
  const PaymentResult.success(this.reference) : success = true, error = null;
  const PaymentResult.failure(this.error) : success = false, reference = null;
}

/// Boundary between the UI and "the bank".
///
/// The demo implementation validates and simulates latency; a real
/// integration would implement this same interface against a sandbox
/// payment API. Screens never talk to a network directly.
abstract interface class PaymentService {
  Future<PaymentResult> send({
    required Contact contact,
    required double amount,
    required double availableBalance,
  });
}

class DemoPaymentService implements PaymentService {
  const DemoPaymentService({this.simulatedDelay = const Duration(milliseconds: 600)});

  final Duration simulatedDelay;

  /// Per-transaction demo limit, mirroring real UPI-style caps.
  static const double maxPerTransaction = 100000;

  @override
  Future<PaymentResult> send({
    required Contact contact,
    required double amount,
    required double availableBalance,
  }) async {
    if (contact.name.trim().isEmpty || contact.handle.trim().isEmpty) {
      return const PaymentResult.failure('Choose a valid contact.');
    }
    if (!amount.isFinite || amount <= 0) {
      return const PaymentResult.failure('Enter an amount greater than zero.');
    }
    if (!availableBalance.isFinite || availableBalance < 0) {
      return const PaymentResult.failure('Demo balance is unavailable.');
    }
    if (amount > maxPerTransaction) {
      return PaymentResult.failure(
          'Demo limit is ${formatINR(maxPerTransaction)} per payment.');
    }
    if (amount > availableBalance) {
      return PaymentResult.failure(
          'Amount is more than the demo wallet balance (${formatINR(availableBalance)}).');
    }
    await Future<void>.delayed(simulatedDelay);
    final reference =
        'DEMO${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    return PaymentResult.success(reference);
  }
}
