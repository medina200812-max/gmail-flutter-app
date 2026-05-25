import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/email_message.dart';
import '../../providers/app_providers.dart';
import '../../widgets/async_state_builder.dart';
import '../../widgets/gmail_bottom_nav.dart';
import '../../widgets/user_avatar.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const routeName = 'profile';
  static const routePath = '/mail/profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider);
    final inbox = ref.watch(mailboxProvider(MailboxType.inbox));
    final sent = ref.watch(mailboxProvider(MailboxType.sent));
    final drafts = ref.watch(draftsProvider);
    final starred = ref.watch(starredEmailsProvider);

    int safeLength<T>(AsyncValue<List<T>> value) =>
        value.maybeWhen(data: (items) => items.length, orElse: () => 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: () => context.push(NotificationsScreen.routePath),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            onPressed: () => context.push(SettingsScreen.routePath),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      bottomNavigationBar: const GmailBottomNav(currentLocation: routePath),
      body: AsyncStateBuilder(
        value: profile,
        loadingMessage: 'Loading profile...',
        onRetry: () => ref.invalidate(currentUserProfileProvider),
        data: (user) {
          if (user == null) {
            return const Center(
              child: Text('Profile data is not available yet.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      UserAvatar(
                        name: user.displayName,
                        photoUrl: user.photoUrl,
                        radius: 42,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        user.displayName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (user.bio.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(user.bio, textAlign: TextAlign.center),
                      ],
                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: () =>
                            context.push(EditProfileScreen.routePath),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit profile'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.25,
                children: [
                  _StatCard(
                    label: 'Inbox',
                    value: safeLength(inbox).toString(),
                    icon: Icons.inbox_outlined,
                  ),
                  _StatCard(
                    label: 'Sent',
                    value: safeLength(sent).toString(),
                    icon: Icons.send_outlined,
                  ),
                  _StatCard(
                    label: 'Drafts',
                    value: safeLength(drafts).toString(),
                    icon: Icons.description_outlined,
                  ),
                  _StatCard(
                    label: 'Starred',
                    value: safeLength(starred).toString(),
                    icon: Icons.star_outline_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications_active_outlined),
                      title: const Text('Notifications'),
                      subtitle: Text(
                        user.notificationsEnabled ? 'Enabled' : 'Muted',
                      ),
                      onTap: () => context.push(NotificationsScreen.routePath),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.settings_outlined),
                      title: const Text('Settings'),
                      subtitle: const Text(
                        'Manage sync, signature, and preferences',
                      ),
                      onTap: () => context.push(SettingsScreen.routePath),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon),
            const Spacer(),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 4),
            Text(label),
          ],
        ),
      ),
    );
  }
}
