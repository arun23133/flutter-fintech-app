/// Small formatting helpers with no third-party dependency.
/// Indian digit grouping (lakh/crore style): 1234567 -> 12,34,567.
String formatINR(double amount, {bool showSign = false}) {
  if (!amount.isFinite) return '\u20B9\u2014'; // never render NaN/Infinity as money
  // Round once, in paise, so 1.999 -> ₹2 (not ₹1.100) and -0.001 -> ₹0.
  final totalPaise = (amount.abs() * 100).round();
  final sign = totalPaise == 0 ? '' : (amount < 0 ? '-' : (showSign ? '+' : ''));
  final whole = totalPaise ~/ 100;
  final paise = totalPaise % 100;
  final grouped = _indianGrouping(whole.toString());
  final decimals = paise == 0 ? '' : '.${paise.toString().padLeft(2, '0')}';
  return '$sign\u20B9$grouped$decimals';
}

String _indianGrouping(String digits) {
  if (digits.length <= 3) return digits;
  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return [...parts, last3].join(',');
}

String formatDate(DateTime date) {
  const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// Parses a user-typed amount. Returns null for empty/invalid/non-positive
/// input. Strict on purpose: digits with optional grouping commas and at
/// most two decimals — "1e5", "Infinity", "NaN", "-5" and "1.234" are
/// rejected rather than silently becoming money.
double? parseAmount(String input) {
  final cleaned = input.replaceAll(',', '').trim();
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(cleaned)) return null;
  final value = double.tryParse(cleaned);
  if (value == null || !value.isFinite || value <= 0) return null;
  return value;
}
