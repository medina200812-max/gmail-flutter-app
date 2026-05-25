import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/email_message.dart';
import '../utils/firestore_helpers.dart';
import 'user_avatar.dart';

class EmailTile extends StatelessWidget {
  const EmailTile({
    super.key,
    required this.message,
    required this.onTap,
    required this.onStarToggle,
  });

  final EmailMessage message;
  final VoidCallback onTap;
  final VoidCallback onStarToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final senderLabel = message.isSent && message.recipientEmails.isNotEmpty
        ? 'To ${message.recipientEmails.first}'
        : message.senderName;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: UserAvatar(name: senderLabel, radius: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            senderLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: message.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatMessageDate(message.sentAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: message.isRead
                                ? colorScheme.onSurfaceVariant
                                : AppColors.unreadAccent,
                            fontWeight: message.isRead
                                ? FontWeight.w400
                                : FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message.primaryTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: message.isRead
                            ? FontWeight.w400
                            : FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            message.preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (message.hasAttachments) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.attachment_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                        ],
                        IconButton(
                          onPressed: onStarToggle,
                          icon: Icon(
                            message.isStarred
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: message.isStarred
                                ? AppColors.yellow
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
