import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/email_message.dart';
import '../../providers/app_providers.dart';
import '../../widgets/async_state_builder.dart';
import '../../widgets/empty_state_card.dart';
import '../../widgets/email_tile.dart';
import 'archive_screen.dart';
import 'email_detail_screen.dart';
import 'inbox_screen.dart';
import 'sent_screen.dart';
import 'spam_screen.dart';
import 'starred_emails_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  static const routeName = 'search';
  static const routePath = '/mail/search';

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final asyncEmails = ref.watch(searchableEmailsProvider);

    List<EmailMessage> applySearch(List<EmailMessage> emails) {
      final query = _controller.text.trim().toLowerCase();
      if (query.isEmpty) {
        return emails;
      }
      return emails.where((message) {
        return message.senderName.toLowerCase().contains(query) ||
            message.senderEmail.toLowerCase().contains(query) ||
            message.subject.toLowerCase().contains(query) ||
            message.body.toLowerCase().contains(query) ||
            message.preview.toLowerCase().contains(query);
      }).toList();
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 10,
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search in mail',
            filled: true,
            fillColor: colorScheme.surface,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: IconButton(
              onPressed: _controller.text.isEmpty
                  ? null
                  : () {
                      _controller.clear();
                      setState(() {});
                    },
              icon: const Icon(Icons.close_rounded),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(26),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (_controller.text.trim().isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _SearchChip(
                    label: 'Inbox',
                    onTap: () => context.go(InboxScreen.routePath),
                  ),
                  _SearchChip(
                    label: 'Starred',
                    onTap: () => context.go(StarredEmailsScreen.routePath),
                  ),
                  _SearchChip(
                    label: 'Sent',
                    onTap: () => context.go(SentScreen.routePath),
                  ),
                  _SearchChip(
                    label: 'Archive',
                    onTap: () => context.go(ArchiveScreen.routePath),
                  ),
                  _SearchChip(
                    label: 'Spam',
                    onTap: () => context.go(SpamScreen.routePath),
                  ),
                ],
              ),
            ),
          Expanded(
            child: AsyncStateBuilder<List<EmailMessage>>(
              value: asyncEmails,
              loadingMessage: 'Searching your mailbox...',
              onRetry: () => ref.invalidate(searchableEmailsProvider),
              data: (emails) {
                final filtered = applySearch(emails);
                if (filtered.isEmpty) {
                  return const EmptyStateCard(
                    icon: Icons.search_off_rounded,
                    title: 'No matching emails',
                    subtitle:
                        'Try a sender name, subject, body text, or a different keyword.',
                  );
                }

                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final message = filtered[index];
                    return EmailTile(
                      message: message,
                      onTap: () =>
                          context.push(EmailDetailScreen.pathFor(message.id)),
                      onStarToggle: () async {
                        await ref
                            .read(emailRepositoryProvider)
                            .setStarred(
                              emailId: message.id,
                              isStarred: !message.isStarred,
                            );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchChip extends StatelessWidget {
  const _SearchChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(label: Text(label), onPressed: onTap);
  }
}
