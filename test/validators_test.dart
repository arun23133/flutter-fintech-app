import 'package:flutter_fintech_app/services/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('email validation', () {
    expect(Validators.email('arun@example.com'), isNull);
    expect(Validators.email('arun@example'), isNotNull);
    expect(Validators.email(''), isNotNull);
  });

  test('Indian mobile validation', () {
    expect(Validators.indianMobile('9876543210'), isNull);
    expect(Validators.indianMobile('+91 98765 43210'), isNull);
    expect(Validators.indianMobile('1234567890'), isNotNull);
    expect(Validators.indianMobile('98765'), isNotNull);
  });

  test('amount validation against balance', () {
    expect(Validators.amount('500', availableBalance: 1000), isNull);
    expect(Validators.amount('1500', availableBalance: 1000), isNotNull);
    expect(Validators.amount('0', availableBalance: 1000), isNotNull);
    expect(Validators.amount('abc', availableBalance: 1000), isNotNull);
  });

  test('email and mobile reject lookalikes', () {
    expect(Validators.email('a@.com'), isNotNull);
    expect(Validators.email('a@b..com'), isNotNull);
    expect(Validators.email('.a@b.com'), isNotNull);
    expect(Validators.indianMobile('call 9876543210'), isNotNull);
    expect(Validators.amount('1e5', availableBalance: 1000000), isNotNull);
  });
}
