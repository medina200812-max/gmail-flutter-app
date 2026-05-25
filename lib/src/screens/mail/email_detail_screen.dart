import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../constants/app_colors.dart';
import '../../models/compose_screen_payload.dart';
import '../../models/email_message.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_exception.dart';
import '../../utils/firestore_helpers.dart';
import '../../widgets/async_state_builder.dart';
import '../../widgets/user_avatar.dart';
import 'compose_email_screen.dart';

class EmailDetailScreen extends ConsumerStatefulWidget {
  const EmailDetailScreen({
    super.key,
    required this.emailId,
    this.openedFromStarred = false,
  });

  final String emailId;
  final bool openedFromStarred;

  static const routeName = 'email-detail';
  static const routePath = '/mail/email/:emailId';

  static String pathFor(String emailId, {bool openedFromStarred = false}) {
    if (!openedFromStarred) {
      return '/mail/email/$emailId';
    }
    return '/mail/email/$emailId?from=starred';
  }

  @override
  ConsumerState<EmailDetailScreen> createState() => _EmailDetailScreenState();
}

class _EmailDetailScreenState extends ConsumerState<EmailDetailScreen> {
  bool _hasMarkedRead = false;

  Future<void> _markReadIfNeeded(EmailMessage message) async {
    if (_hasMarkedRead || message.isRead) {
      return;
    }
    _hasMarkedRead = true;
    try {
      await ref
          .read(emailRepositoryProvider)
          .markRead(emailId: message.id, isRead: true);
    } catch (_) {}
  }

  Future<void> _moveEmail(EmailMessage message, MailboxType destination) async {
    try {
      await ref
          .read(emailRepositoryProvider)
          .moveEmail(message: message, destination: destination);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Moved to ${destination.title.toLowerCase()}')),
      );
      context.pop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      final messageText = error is AppException
          ? error.message
          : 'Unable to move this email.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(messageText)));
    }
  }

  Future<void> _restore(EmailMessage message) async {
    try {
      await ref.read(emailRepositoryProvider).restoreEmail(message);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Email restored.')));
      context.pop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      final messageText = error is AppException
          ? error.message
          : 'Unable to restore this email.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(messageText)));
    }
  }

  Future<void> _toggleStar(EmailMessage message) async {
    try {
      await ref
          .read(emailRepositoryProvider)
          .setStarred(emailId: message.id, isStarred: !message.isStarred);
      if (!mounted) {
        return;
      }
      if (widget.openedFromStarred && message.isStarred) {
        context.pop();
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      final messageText = error is AppException
          ? error.message
          : 'Unable to update the star state.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(messageText)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncMessage = ref.watch(emailByIdProvider(widget.emailId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: AsyncStateBuilder<EmailMessage?>(
        value: asyncMessage,
        loadingMessage: 'Opening email...',
        data: (message) {
          if (message == null) {
            return const Center(child: Text('This email could not be found.'));
          }

          _markReadIfNeeded(message);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      message.primaryTitle,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(fontSize: 28),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _toggleStar(message),
                    icon: Icon(
                      message.isStarred
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: message.isStarred
                          ? AppColors.yellow
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserAvatar(name: message.senderName, radius: 24),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message.senderName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          message.senderEmail,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'to ${message.recipientEmails.join(', ')}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatDetailDate(message.sentAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () => _moveEmail(message, MailboxType.archive),
                    icon: const Icon(Icons.archive_outlined),
                    label: const Text('Archive'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _moveEmail(message, MailboxType.trash),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Trash'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _moveEmail(message, MailboxType.spam),
                    icon: const Icon(Icons.report_gmailerrorred_outlined),
                    label: const Text('Spam'),
                  ),
                  if (message.mailbox == MailboxType.trash ||
                      message.mailbox == MailboxType.spam ||
                      message.mailbox == MailboxType.archive)
                    FilledButton.tonalIcon(
                      onPressed: () => _restore(message),
                      icon: const Icon(Icons.restore_rounded),
                      label: const Text('Restore'),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                message.body.trim().isEmpty
                    ? 'This message has no body.'
                    : message.body.trim(),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textPrimary,
                  height: 1.65,
                ),
              ),
              if (message.attachments.isNotEmpty) ...[
                const SizedBox(height: 26),
                Text(
                  'Attachments',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                ...message.attachments.map(
                  (attachment) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.image_outlined),
                      title: Text(
                        attachment.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${(attachment.sizeBytes / 1024).toStringAsFixed(1)} KB',
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 26),
              ElevatedButton.icon(
                onPressed: () => context.push(
                  ComposeEmailScreen.routePath,
                  extra: ComposeScreenPayload(replyTo: message),
                ),
                icon: const Icon(Icons.reply_rounded),
                label: const Text('Reply'),
              ),
            ],
          );
        },
      ),
    );
  }
}
