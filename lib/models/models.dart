enum TransactionType { income, expense, transfer }

class Transaction {
  final String id;
  final String title;
  final String category;
  final double amount; // positive = money in, negative = money out
  final DateTime date;
  final TransactionType type;
  final String? note;
  final String status; // e.g. Completed, Pending (demo values only)
  final String? reference; // payment-service reference, when one exists

  const Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.type,
    this.note,
    this.status = 'Completed',
    this.reference,
  });

  bool get isIncome => amount > 0;
}

class Wallet {
  final String name;
  final double balance;
  final String currency;
  const Wallet({required this.name, required this.balance, this.currency = 'INR'});

  Wallet copyWith({double? balance}) =>
      Wallet(name: name, balance: balance ?? this.balance, currency: currency);
}

class PaymentCard {
  final String holder;
  final String last4;
  final String expiry;
  final String network;
  final bool isFrozen;
  final double monthlyLimit;
  final double spentThisMonth;
  const PaymentCard({
    required this.holder,
    required this.last4,
    required this.expiry,
    required this.network,
    this.isFrozen = false,
    this.monthlyLimit = 50000,
    this.spentThisMonth = 0,
  });

  double get limitFraction =>
      monthlyLimit <= 0 ? 0 : (spentThisMonth / monthlyLimit).clamp(0.0, 1.0);

  PaymentCard copyWith({bool? isFrozen, double? monthlyLimit}) => PaymentCard(
        holder: holder,
        last4: last4,
        expiry: expiry,
        network: network,
        isFrozen: isFrozen ?? this.isFrozen,
        monthlyLimit: monthlyLimit ?? this.monthlyLimit,
        spentThisMonth: spentThisMonth,
      );
}

class Contact {
  final String name;
  final String handle; // e.g. a UPI-style id shown in the demo
  const Contact({required this.name, required this.handle});
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}

enum NotificationKind { payment, security, offer, system }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime date;
  final NotificationKind kind;
  final bool isRead;
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    required this.kind,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        date: date,
        kind: kind,
        isRead: isRead ?? this.isRead,
      );
}

class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String city;
  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  UserProfile copyWith({String? name, String? email, String? phone, String? city}) =>
      UserProfile(
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        city: city ?? this.city,
      );
}

class AppSettings {
  final bool darkMode;
  final bool notificationsEnabled;
  final bool hideBalance;
  final bool biometricLock;
  const AppSettings({
    this.darkMode = false,
    this.notificationsEnabled = true,
    this.hideBalance = false,
    this.biometricLock = false,
  });

  AppSettings copyWith({
    bool? darkMode,
    bool? notificationsEnabled,
    bool? hideBalance,
    bool? biometricLock,
  }) =>
      AppSettings(
        darkMode: darkMode ?? this.darkMode,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        hideBalance: hideBalance ?? this.hideBalance,
        biometricLock: biometricLock ?? this.biometricLock,
      );
}
