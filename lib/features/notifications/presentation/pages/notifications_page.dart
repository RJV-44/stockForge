import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/services/firestore_service.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../shared/widgets/app_scaffold.dart';

/// Displays low-stock, order, and delivery notifications from Firestore.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();

    return AppScaffold(
      title: 'Notifications',
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: firestore.watch('notifications', orderBy: 'createdAt'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoader(message: 'Loading notifications...');
          }
          if (snapshot.hasError) {
            return AppError(
              message: 'Unable to load notifications: ${snapshot.error}',
            );
          }
          final notifications = snapshot.data ?? const [];
          if (notifications.isEmpty) {
            return const AppEmptyState(
              title: 'No Notifications',
              description: 'You are all caught up on alerts and updates.',
              icon: Icons.notifications_none_rounded,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = notifications[index];
              final isRead = item['isRead'] as bool? ?? false;
              final title = (item['title'] ?? 'Alert').toString();
              final body = (item['body'] ?? '').toString();
              final id = (item['id'] ?? '').toString();
              final targetRoute = item['targetRoute'] as String?;

              return Card(
                color: isRead ? Colors.white : const Color(0xFFF0FDF4),
                child: ListTile(
                  leading: Icon(
                    isRead
                        ? Icons.notifications_none_rounded
                        : Icons.notifications_active_rounded,
                    color: const Color(0xFF006C44),
                  ),
                  title: Text(
                    title,
                    style: TextStyle(
                      fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  subtitle: body.isNotEmpty ? Text(body) : null,
                  trailing: isRead
                      ? null
                      : const Icon(
                          Icons.circle,
                          size: 10,
                          color: Color(0xFF006C44),
                        ),
                  onTap: () async {
                    if (id.isNotEmpty && !isRead) {
                      await firestore.update('notifications', id, {
                        'isRead': true,
                      });
                    }
                    if (!context.mounted) return;
                    if (targetRoute != null && targetRoute.isNotEmpty) {
                      Navigator.pushNamed(context, targetRoute);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
