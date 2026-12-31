import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/formatters.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';

class NotificationsScreen extends StatelessWidget {
  final AppState state;
  const NotificationsScreen({super.key, required this.state});

  IconData _icon(NotificationKind kind) => switch (kind) {
        NotificationKind.payment => Icons.payments_outlined,
        NotificationKind.security => Icons.shield_outlined,
        NotificationKind.offer => Icons.local_offer_outlined,
        NotificationKind.system => Icons.info_outline,
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Notifications'),
          actions: [
            TextButton(
              onPressed: state.unreadCount == 0 ? null : state.markAllNotificationsRead,
              child: const Text('Mark all read'),
            ),
          ],
        ),
        body: ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            if (state.notifications.isEmpty) {
              return const EmptyState(icon: Icons.notifications_none,
                  title: 'No notifications', message: 'Updates will appear here.');
            }
            return ListView(children: [
              const DemoBanner(),
              for (final n in state.notifications)
                ListTile(
                  leading: CircleAvatar(child: Icon(_icon(n.kind), size: 20)),
                  title: Text(n.title,
                      style: TextStyle(
                          fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
                  subtitle: Text('${n.body}\n${formatDate(n.date)}'),
                  isThreeLine: true,
                  trailing: n.isRead
                      ? null
                      : const Icon(Icons.circle, size: 10, color: Colors.blue),
                  onTap: () => state.markNotificationRead(n.id),
                ),
            ]);
          },
        ),
      );
}
