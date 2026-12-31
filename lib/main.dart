import 'package:flutter/material.dart';
import 'screens/analytics_screen.dart';
import 'screens/cards_screen.dart';
import 'screens/home_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/send_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/wallet_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() => runApp(const FintechApp());

/// App entry. Owns the single [AppState] (ChangeNotifier) and rebuilds
/// the theme when settings change — no third-party state package needed.
class FintechApp extends StatefulWidget {
  const FintechApp({super.key});
  @override
  State<FintechApp> createState() => _FintechAppState();
}

class _FintechAppState extends State<FintechApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _state,
        builder: (context, _) => MaterialApp(
          title: 'Flutter Fintech (Demo)',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _state.settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: AppShell(state: _state),
        ),
      );
}

class AppShell extends StatefulWidget {
  final AppState state;
  const AppShell({super.key, required this.state});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  void _go(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final screens = [
      HomeScreen(state: state,
          onSend: () => _go(2), onWallet: () => _go(1),
          onCards: () => _go(3), onAnalytics: () => _go(4)),
      WalletScreen(state: state),
      SendScreen(state: state),
      CardsScreen(state: state),
      AnalyticsScreen(state: state),
    ];
    const titles = ['Home', 'Wallet', 'Send money', 'Cards', 'Analytics'];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index]),
        actions: [
          ListenableBuilder(
            listenable: state,
            builder: (context, _) => IconButton(
              tooltip: 'Notifications',
              icon: Badge(
                isLabelVisible: state.unreadCount > 0,
                label: Text('${state.unreadCount}'),
                child: const Icon(Icons.notifications_outlined),
              ),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => NotificationsScreen(state: state))),
            ),
          ),
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => ProfileScreen(state: state))),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(state: state))),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet), label: 'Wallet'),
          NavigationDestination(icon: Icon(Icons.send_outlined),
              selectedIcon: Icon(Icons.send), label: 'Send'),
          NavigationDestination(icon: Icon(Icons.credit_card_outlined),
              selectedIcon: Icon(Icons.credit_card), label: 'Cards'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart), label: 'Analytics'),
        ],
      ),
    );
  }
}
