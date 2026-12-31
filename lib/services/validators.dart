import 'formatters.dart';

/// Pure form validators shared by every screen. Each returns an error
/// message or null, matching Flutter's `TextFormField.validator` shape,
/// and each is unit-tested in `test/validators_test.dart`.
class Validators {
  static String? required(String? value, String field) =>
      (value == null || value.trim().isEmpty) ? '$field is required.' : null;

  static String? name(String? value) {
    final base = required(value, 'Name');
    if (base != null) return base;
    if (value!.trim().length < 2) return 'Enter your full name.';
    return null;
  }

  static String? email(String? value) {
    final base = required(value, 'Email');
    if (base != null) return base;
    final trimmed = value!.trim();
    final parts = trimmed.split('@');
    final domainParts = parts.length == 2 ? parts.last.split('.') : const <String>[];
    final valid = parts.length == 2 &&
        parts.first.isNotEmpty &&
        !parts.first.startsWith('.') &&
        !parts.first.endsWith('.') &&
        domainParts.length >= 2 &&
        domainParts.every((p) => p.isNotEmpty) &&
        domainParts.last.length >= 2 &&
        !trimmed.contains(RegExp(r'\s'));
    if (!valid) return 'Enter a valid email address.';
    return null;
  }

  /// Indian mobile: optional +91/91/0 prefix, then 10 digits starting 6-9.
  static String? indianMobile(String? value) {
    final base = required(value, 'Mobile number');
    if (base != null) return base;
    // Only digits, spaces, hyphens and one leading + are allowed, so
    // "call 9876543210" cannot sneak through digit-stripping.
    if (!RegExp(r'^\+?[\d\s-]+$').hasMatch(value!.trim())) {
      return 'Enter a valid 10-digit Indian mobile number.';
    }
    var digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('91') && digits.length == 12) digits = digits.substring(2);
    if (digits.startsWith('0') && digits.length == 11) digits = digits.substring(1);
    if (digits.length != 10 || !'6789'.contains(digits[0])) {
      return 'Enter a valid 10-digit Indian mobile number.';
    }
    return null;
  }

  static String? amount(String? value, {required double availableBalance}) {
    if (value == null || value.trim().isEmpty) return 'Enter an amount.';
    final parsed = parseAmount(value);
    if (parsed == null) return 'Enter an amount greater than zero.';
    if (parsed > availableBalance) {
      return 'Amount is more than the demo balance (${formatINR(availableBalance)}).';
    }
    return null;
  }

  static String? note(String? value, {int maxLength = 80}) {
    if (value != null && value.trim().length > maxLength) {
      return 'Keep the note under $maxLength characters.';
    }
    return null;
  }
}
