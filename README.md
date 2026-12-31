# Flutter Fintech App

A complete Flutter fintech app prototype — home, wallet, send-money, cards, analytics,
notifications, profile and settings — built with real app structure (shared state, services layer,
validated forms, dark mode) without pretending to be a bank. No third-party packages.

> **Status — code-complete, not compiled in this environment.** This project was written as
> Dart/Flutter source on a machine without the Flutter SDK, so it has **not** been built or run
> here. Run `flutter pub get` and `flutter run` on your machine, and please open an issue if
> anything fails on your Flutter version.
>
> **All data is demo data.** Balances, cards, contacts and transactions are fictional, labelled
> "demo" in the UI, and no money can move. There is no backend, login, or payment provider.
> State resets when the app restarts.

## Problem

Fintech UIs look simple but hide a lot of structure: currency formatting with Indian digit
grouping, transaction search/filtering, amount validation against a balance, card freeze/limit
states, spend analytics, and keeping every screen consistent after a payment. This project
implements those pieces cleanly so they can be reused or extended.

## Features

- **Home** — balance card with hide/show, money-in/out, quick actions, recent transactions
  (tap through to details)
- **Wallet** — money-in/out summary, text search, All/Income/Expense/Transfer filters, empty state
- **Transaction details** — amount, status, category, type, date, reference, note, share-receipt action
- **Send money** — contact picker, quick-amount chips, `Form` validation (contact required, amount
  > 0 and ≤ balance, note length), review dialog, simulated processing, then balance + history +
  notifications update together
- **Cards** — masked card visuals, freeze/unfreeze, monthly-limit slider with spend progress and
  over-80% warning colour
- **Analytics** — savings-rate, top-category and spend-by-category computed from live state;
  weekly-spend and monthly income-vs-expense charts use labelled static demo series
- **Notifications** — unread badge in the app bar, mark read / mark all read, typed icons;
  demo payments create a notification
- **Profile** — validated edit form (name, email, Indian mobile, city) saved to shared state
- **Settings** — dark mode (applies app-wide), hide balance, notification and biometric-lock
  toggles (labelled demo), reset demo data with confirmation
- **Helpers** — `formatINR` with Indian grouping (₹12,34,567), `parseAmount`, date formatting,
  shared `Validators` — all unit-tested, no third-party packages
- Material 3 light + dark themes, bottom navigation with `IndexedStack` (tab state preserved)

## Screenshots

No screenshots are included yet — adding fake or mocked screenshots would be misleading, and the
app has not been compiled in this environment. After running it locally, capture real screenshots
(Home balance card, Wallet search, Send review dialog, Analytics charts, dark-mode Settings) into
`docs/screenshots/`.

## Quickstart

Requirements: Flutter SDK 3.22+ (Dart 3.3+).

```bash
git clone https://github.com/arun23133/flutter-fintech-app.git
cd flutter-fintech-app
flutter pub get
flutter run          # pick a device/emulator
flutter test         # formatter, validator and app-state tests
flutter analyze
```

Note: this repo contains the Dart app code (`lib/`, `test/`, `pubspec.yaml`). If your checkout has
no `android/`/`ios/` folders, generate platform scaffolding once with:

```bash
flutter create . --project-name flutter_fintech_app
```

That command adds platform folders without overwriting `lib/`.

Reuse pieces in another app: see [examples/example_usage.md](examples/example_usage.md).

## Architecture

```
lib/
  main.dart                        App entry, theme mode from settings, nav shell + badges
  state/app_state.dart             Single source of truth (ChangeNotifier)
  theme/app_theme.dart             Material 3 light/dark themes and colour tokens
  models/models.dart               Transaction, Wallet, PaymentCard, Contact,
                                   AppNotification, UserProfile, AppSettings
  data/demo_data.dart              Fictional demo data (labelled in UI)
  services/formatters.dart         INR formatting, amount parsing, dates
  services/validators.dart         Shared form validators (email, mobile, amount…)
  services/payment_service.dart    PaymentService interface + demo implementation
  widgets/common_widgets.dart      Demo banner, transaction tile, section header, empty state
  screens/
    home_screen.dart               Balance, quick actions, recent activity
    wallet_screen.dart             Search + filterable transaction list
    transaction_detail_screen.dart Receipt-style detail page
    send_screen.dart               Validated send flow (front-end only)
    cards_screen.dart              Cards with freeze + limit controls
    analytics_screen.dart          Insights, weekly/monthly/category charts
    notifications_screen.dart      Notification centre with read state
    profile_screen.dart            Validated profile editing
    settings_screen.dart           Appearance, privacy, reset demo data
test/
  formatters_test.dart             INR grouping + amount parsing
  validators_test.dart             Email / mobile / amount validation
  app_state_test.dart              Payment side effects, rejection, reset
```

**State management:** Flutter's built-in `ChangeNotifier` + `ListenableBuilder`, deliberately —
zero dependencies, and `AppState` is the only mutable object. Screens receive it from the shell
and call intent methods (`sendPayment`, `toggleCardFrozen`, `markAllNotificationsRead`, …);
migrating to Provider/Riverpod later means wrapping the same class, not rewriting screens.
**Services:** screens never simulate payments directly — `PaymentService` is the boundary a real
sandbox API would implement, with validation and latency in the demo implementation.

## Limitations (honest)

- **Not compiled in this environment** (no Flutter SDK here) — code-complete
  Dart/Flutter source; run `flutter pub get`, `flutter analyze`,
  `flutter test` and `flutter run` on your machine and open an issue if
  anything fails on your Flutter version. No screenshots are bundled
  rather than staging fake ones.
- All balances, cards, contacts and transactions are fictional demo data
  labelled in the UI; there is no backend, login or payment provider, no
  money can move, and state resets on restart (no persistence yet).
- Platform scaffolding (`android/`/`ios/`) is generated once with
  `flutter create . --project-name flutter_fintech_app` (see Quickstart).

## Roadmap

- [ ] Build and verify on Android + iOS and add real screenshots (CI for `flutter analyze` + test is included)
- [ ] Local persistence (e.g. Hive/SQLite) so demo state survives restarts
- [ ] PIN entry and biometric-unlock flow (mock, clearly labelled)
- [ ] Budgets/goals, bill reminders, statement export (PDF/CSV)
- [ ] Connect to a sandbox payment API (test mode only, clearly labelled)

## Contributing

Issues and pull requests are welcome. Keep demo data clearly labelled, never commit real
card/account details or API keys, and run `flutter analyze` + `flutter test` before opening a PR.
Mention your Flutter version if you fix a build issue.

## License

MIT — see [LICENSE](LICENSE).
