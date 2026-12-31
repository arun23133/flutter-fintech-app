import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  final AppState state;
  const SettingsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final s = state.settings;
            return ListView(children: [
              const DemoBanner(),
              const SectionHeader(title: 'Appearance'),
              SwitchListTile(
                title: const Text('Dark mode'),
                subtitle: const Text('Applies immediately across the app'),
                value: s.darkMode,
                onChanged: (v) => state.updateSettings(s.copyWith(darkMode: v)),
              ),
              SwitchListTile(
                title: const Text('Hide balance'),
                subtitle: const Text('Mask amounts on the home screen'),
                value: s.hideBalance,
                onChanged: (v) => state.updateSettings(s.copyWith(hideBalance: v)),
              ),
              const SectionHeader(title: 'Notifications & security'),
              SwitchListTile(
                title: const Text('Notifications'),
                subtitle: const Text('Payment and security alerts (demo)'),
                value: s.notificationsEnabled,
                onChanged: (v) => state.updateSettings(s.copyWith(notificationsEnabled: v)),
              ),
              SwitchListTile(
                title: const Text('Biometric lock'),
                subtitle: const Text('Demo toggle — no real biometric check runs'),
                value: s.biometricLock,
                onChanged: (v) => state.updateSettings(s.copyWith(biometricLock: v)),
              ),
              const SectionHeader(title: 'Demo data'),
              ListTile(
                leading: const Icon(Icons.restart_alt),
                title: const Text('Reset demo data'),
                subtitle: const Text('Restore the original fictional balance and history'),
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Reset demo data?'),
                      content: const Text(
                          'Your demo payments and profile edits on this device will be cleared.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel')),
                        FilledButton(onPressed: () => Navigator.pop(context, true),
                            child: const Text('Reset')),
                      ],
                    ),
                  );
                  if (confirmed == true && context.mounted) {
                    state.resetDemoData();
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Demo data reset.')));
                  }
                },
              ),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('About'),
                subtitle: Text('Flutter Fintech demo by Arun Patil. '
                    'All data is fictional; no real money or account is connected.'),
              ),
            ]);
          },
        ),
      );
}
