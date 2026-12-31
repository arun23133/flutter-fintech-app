import '../models/models.dart';

/// DEMO DATA ONLY. Every balance, card, contact and transaction below is
/// fictional sample data for UI development. No real account is connected,
/// and the UI labels it as demo on every screen.
class DemoData {
  static const wallet = Wallet(name: 'Main Wallet', balance: 24500.75);

  static const profile = UserProfile(
    name: 'Arun Patil',
    email: 'arun@example.com',
    phone: '9876543210',
    city: 'Belagavi',
  );

  static final transactions = <Transaction>[
    Transaction(id: 't1', title: 'Salary credit', category: 'Income', amount: 85000, date: DateTime(2026, 12, 1), type: TransactionType.income),
    Transaction(id: 't2', title: 'Groceries', category: 'Food', amount: -2340, date: DateTime(2026, 12, 3), type: TransactionType.expense),
    Transaction(id: 't3', title: 'Electricity bill', category: 'Bills', amount: -1180, date: DateTime(2026, 12, 5), type: TransactionType.expense),
    Transaction(id: 't4', title: 'Sent to Priya', category: 'Transfer', amount: -5000, date: DateTime(2026, 12, 8), type: TransactionType.transfer, note: 'Dinner split'),
    Transaction(id: 't5', title: 'Freelance payout', category: 'Income', amount: 15000, date: DateTime(2026, 12, 12), type: TransactionType.income),
    Transaction(id: 't6', title: 'Metro card recharge', category: 'Travel', amount: -500, date: DateTime(2026, 12, 15), type: TransactionType.expense),
    Transaction(id: 't7', title: 'Dinner with friends', category: 'Food', amount: -1875, date: DateTime(2026, 12, 18), type: TransactionType.expense),
    Transaction(id: 't8', title: 'Mobile recharge', category: 'Bills', amount: -299, date: DateTime(2026, 12, 20), type: TransactionType.expense),
    Transaction(id: 't9', title: 'Rent', category: 'Housing', amount: -12000, date: DateTime(2026, 12, 21), type: TransactionType.expense),
    Transaction(id: 't10', title: 'Cashback', category: 'Income', amount: 249, date: DateTime(2026, 12, 22), type: TransactionType.income),
  ];

  static const cards = <PaymentCard>[
    PaymentCard(holder: 'ARUN PATIL', last4: '4242', expiry: '09/28', network: 'Visa',
        monthlyLimit: 50000, spentThisMonth: 18450),
    PaymentCard(holder: 'ARUN PATIL', last4: '1005', expiry: '03/27', network: 'RuPay',
        isFrozen: true, monthlyLimit: 25000, spentThisMonth: 3200),
  ];

  static const contacts = <Contact>[
    Contact(name: 'Priya Sharma', handle: 'priya@demo'),
    Contact(name: 'Rahul Verma', handle: 'rahul@demo'),
    Contact(name: 'Sneha Kulkarni', handle: 'sneha@demo'),
    Contact(name: 'Amit Desai', handle: 'amit@demo'),
    Contact(name: 'Kavya Nair', handle: 'kavya@demo'),
    Contact(name: 'Vikram Singh', handle: 'vikram@demo'),
  ];

  static final notifications = <AppNotification>[
    AppNotification(id: 'n1', title: 'Salary credited (demo)',
        body: '₹85,000 was credited to your demo wallet.',
        date: DateTime(2026, 12, 1), kind: NotificationKind.payment),
    AppNotification(id: 'n2', title: 'New device sign-in (demo)',
        body: 'A sign-in was recorded for this demo account. Review it in Settings.',
        date: DateTime(2026, 12, 10), kind: NotificationKind.security),
    AppNotification(id: 'n3', title: 'Card limit reminder (demo)',
        body: 'Your Visa demo card has used about 37% of its monthly limit.',
        date: DateTime(2026, 12, 19), kind: NotificationKind.system, isRead: true),
    AppNotification(id: 'n4', title: 'Cashback earned (demo)',
        body: 'You earned ₹249 demo cashback this month.',
        date: DateTime(2026, 12, 22), kind: NotificationKind.offer),
  ];

  /// Weekly spend (demo) for the analytics chart, Mon..Sun.
  static const weeklySpend = <double>[1200, 800, 2340, 450, 1875, 3200, 950];

  /// Monthly income vs expense (demo), Jan..Dec truncated to 6 months.
  static const monthlyIncome = <double>[78000, 80000, 82000, 80000, 85000, 100249];
  // December matches the seeded transactions exactly (money out ₹23,194).
  static const monthlyExpense = <double>[41000, 38500, 44200, 39800, 43500, 23194];
  static const monthLabels = ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

}
