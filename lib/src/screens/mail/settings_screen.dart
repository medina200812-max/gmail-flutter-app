import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';
import '../../utils/app_exception.dart';
import '../../widgets/async_state_builder.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const routeName = 'settings';
  static const routePath = '/mail/settings';

  Future<void> _updateSetting(
    BuildContext context,
    WidgetRef ref, {
    required String uid,
    bool? notificationsEnabled,
    bool? signatureEnabled,
    bool? syncOnlyOnWifi,
  }) async {
    try {
      await ref
          .read(userRepositoryProvider)
          .updateProfile(
            uid: uid,
            notificationsEnabled: notificationsEnabled,
            signatureEnabled: signatureEnabled,
            syncOnlyOnWifi: syncOnlyOnWifi,
          );
      if (!context.mounted) {
        return;
      }
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      final message = error is AppException
          ? error.message
          : 'Unable to update settings.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authRepositoryProvider).signOut();
      if (!context.mounted) {
        return;
      }
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      final message = error is AppException
          ? error.message
          : 'Unable to sign out.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: AsyncStateBuilder(
        value: profile,
        loadingMessage: 'Loading settings...',
        onRetry: () => ref.invalidate(currentUserProfileProvider),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('No settings available.'));
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Card(
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      title: const Text('Notifications'),
                      subtitle: const Text('Receive real-time inbox updates'),
                      value: user.notificationsEnabled,
                      onChanged: (value) => _updateSetting(
                        context,
                        ref,
                        uid: user.uid,
                        notificationsEnabled: value,
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile.adaptive(
                      title: const Text('Signature'),
                      subtitle: const Text(
                        'Use a Gmail-style signature preference',
                      ),
                      value: user.signatureEnabled,
                      onChanged: (value) => _updateSetting(
                        context,
                        ref,
                        uid: user.uid,
                        signatureEnabled: value,
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile.adaptive(
                      title: const Text('Sync on Wi-Fi only'),
                      subtitle: const Text(
                        'A presentation-friendly offline guard for heavy uploads',
                      ),
                      value: user.syncOnlyOnWifi,
                      onChanged: (value) => _updateSetting(
                        context,
                        ref,
                        uid: user.uid,
                        syncOnlyOnWifi: value,
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile.adaptive(
                      title: const Text('Dark mode'),
                      subtitle: Text(
                        themeMode == ThemeMode.dark
                            ? 'Using the dark Gmail theme'
                            : 'Using the light Gmail theme',
                      ),
                      value: themeMode == ThemeMode.dark,
                      onChanged: (value) => ref
                          .read(themeModeProvider.notifier)
                          .setDarkMode(value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lock_outline_rounded),
                      title: const Text('Authentication'),
                      subtitle: const Text(
                        'Secure Firebase email and password authentication',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.sync_rounded),
                      title: const Text('Realtime synchronization'),
                      subtitle: const Text(
                        'Powered by Firestore streams and offline cache',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => _logout(context, ref),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout'),
              ),
            ],
          );
        },
      ),
    );
  }
}
