import 'package:flutter_fintech_app/services/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatINR uses Indian digit grouping', () {
    expect(formatINR(500), '\u20B9500');
    expect(formatINR(1234567), '\u20B912,34,567');
    expect(formatINR(-2340), '-\u20B92,340');
    expect(formatINR(15000, showSign: true), '+\u20B915,000');
  });

  test('parseAmount rejects invalid input', () {
    expect(parseAmount(''), isNull);
    expect(parseAmount('abc'), isNull);
    expect(parseAmount('0'), isNull);
    expect(parseAmount('1,500'), 1500);
  });

  test('formatINR rounds in paise without overflow', () {
    expect(formatINR(1.999), '\u20B92');
    expect(formatINR(1.005), '\u20B91'); // binary float: 100.4999... paise
    expect(formatINR(-0.001), '\u20B90');
    expect(formatINR(double.nan), '\u20B9\u2014');
    expect(formatINR(double.infinity), '\u20B9\u2014');
  });

  test('parseAmount rejects exponent, infinity and >2 decimals', () {
    expect(parseAmount('1e5'), isNull);
    expect(parseAmount('Infinity'), isNull);
    expect(parseAmount('NaN'), isNull);
    expect(parseAmount('-5'), isNull);
    expect(parseAmount('1.234'), isNull);
    expect(parseAmount('1,500.50'), 1500.50);
  });
}
