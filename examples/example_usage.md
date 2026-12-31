# Example usage

The app entry point is `lib/main.dart`. To reuse pieces in another Flutter app:

```dart
import 'package:flutter_fintech_app/services/formatters.dart';
import 'package:flutter_fintech_app/services/validators.dart';

void main() {
  print(formatINR(1234567)); // ₹12,34,567
  print(parseAmount('1,500')); // 1500.0
  print(Validators.email('arun@example.com')); // null (valid)
  print(Validators.indianMobile('12345')); // error message
}
```

All screens share one `AppState` (`lib/state/app_state.dart`, a `ChangeNotifier`)
seeded from fictional demo data in `lib/data/demo_data.dart`. A demo payment goes
through `PaymentService` (`lib/services/payment_service.dart`) and then updates
balance, history and notifications together. To connect live data, implement
`PaymentService` against a sandbox API and replace the demo seed data — and keep
demo labelling until real data is actually connected.
