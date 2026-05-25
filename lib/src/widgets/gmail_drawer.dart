import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_copy.dart';
import '../providers/app_providers.dart';
import '../screens/mail/archive_screen.dart';
import '../screens/mail/drafts_screen.dart';
import '../screens/mail/inbox_screen.dart';
import '../screens/mail/sent_screen.dart';
import '../screens/mail/settings_screen.dart';
import '../screens/mail/spam_screen.dart';
import '../screens/mail/starred_emails_screen.dart';
import '../screens/mail/trash_screen.dart';

class GmailDrawer extends ConsumerWidget {
  const GmailDrawer({super.key, required this.currentLocation});

  final String currentLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider);
    final email = profile.maybeWhen(
      data: (value) => value?.email ?? '',
      orElse: () => '',
    );

    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
              child: Row(
                children: [
                  Image.asset(AppAssets.gmailLogo, width: 34, height: 34),
                  const SizedBox(width: 12),
                  Text(
                    AppCopy.appName,
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
            if (email.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                child: Text(
                  email,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            _DrawerItem(
              currentLocation: currentLocation,
              label: 'Inbox',
              icon: Icons.inbox_rounded,
              route: InboxScreen.routePath,
            ),
            _DrawerItem(
              currentLocation: currentLocation,
              label: 'Starred',
              icon: Icons.star_rounded,
              route: StarredEmailsScreen.routePath,
            ),
            _DrawerItem(
              currentLocation: currentLocation,
              label: 'Sent',
              icon: Icons.send_rounded,
              route: SentScreen.routePath,
            ),
            _DrawerItem(
              currentLocation: currentLocation,
              label: 'Drafts',
              icon: Icons.insert_drive_file_outlined,
              route: DraftsScreen.routePath,
            ),
            _DrawerItem(
              currentLocation: currentLocation,
              label: 'Archive',
              icon: Icons.archive_outlined,
              route: ArchiveScreen.routePath,
            ),
            _DrawerItem(
              currentLocation: currentLocation,
              label: 'Spam',
              icon: Icons.report_gmailerrorred_rounded,
              route: SpamScreen.routePath,
            ),
            _DrawerItem(
              currentLocation: currentLocation,
              label: 'Trash',
              icon: Icons.delete_outline_rounded,
              route: TrashScreen.routePath,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Divider(height: 1),
            ),
            _DrawerItem(
              currentLocation: currentLocation,
              label: 'Settings',
              icon: Icons.settings_outlined,
              route: SettingsScreen.routePath,
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.currentLocation,
    required this.label,
    required this.icon,
    required this.route,
  });

  final String currentLocation;
  final String label;
  final IconData icon;
  final String route;

  @override
  Widget build(BuildContext context) {
    final selected = currentLocation == route;

    return ListTile(
      selected: selected,
      selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
      selectedColor: Theme.of(context).colorScheme.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: Icon(icon),
      title: Text(label),
      onTap: () {
        Navigator.of(context).pop();
        context.go(route);
      },
    );
  }
}
