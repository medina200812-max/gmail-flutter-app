import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/app_providers.dart';
import '../../utils/firestore_helpers.dart';
import '../../widgets/async_state_builder.dart';
import '../../widgets/empty_state_card.dart';
import '../../widgets/gmail_bottom_nav.dart';
import 'email_detail_screen.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static const routeName = 'notifications';
  static const routePath = '/mail/notifications';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      bottomNavigationBar: const GmailBottomNav(currentLocation: routePath),
      body: AsyncStateBuilder(
        value: notifications,
        loadingMessage: 'Loading notifications...',
        data: (items) {
          if (items.isEmpty) {
            return const EmptyStateCard(
              icon: Icons.notifications_off_outlined,
              title: 'No notifications',
              subtitle:
                  'New mail activity, sent confirmations, and status updates will appear here.',
            );
          }

          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final notification = items[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Icon(
                    notification.isRead
                        ? Icons.notifications_none_rounded
                        : Icons.notifications_active_rounded,
                  ),
                ),
                title: Text(notification.title),
                subtitle: Text(
                  '${notification.body}\n${formatDetailDate(notification.createdAt)}',
                ),
                isThreeLine: true,
                onTap: () async {
                  await ref
                      .read(emailRepositoryProvider)
                      .markNotificationRead(
                        notificationId: notification.id,
                        isRead: true,
                      );
                  if (notification.emailId != null && context.mounted) {
                    context.push(
                      EmailDetailScreen.pathFor(notification.emailId!),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
