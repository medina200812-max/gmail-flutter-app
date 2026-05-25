import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_colors.dart';
import '../providers/app_providers.dart';
import 'user_avatar.dart';

class GmailSearchBar extends ConsumerWidget {
  const GmailSearchBar({
    super.key,
    required this.title,
    required this.onMenuTap,
    required this.onTap,
  });

  final String title;
  final VoidCallback onMenuTap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final profile = ref.watch(currentUserProfileProvider);
    final name = profile.maybeWhen(
      data: (value) => value?.displayName ?? 'User',
      orElse: () => 'User',
    );
    final photoUrl = profile.maybeWhen(
      data: (value) => value?.photoUrl,
      orElse: () => null,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Material(
        color: colorScheme.surface,
        elevation: 0,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: onMenuTap,
                  icon: const Icon(Icons.menu_rounded),
                ),
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                UserAvatar(name: name, photoUrl: photoUrl, radius: 18),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
