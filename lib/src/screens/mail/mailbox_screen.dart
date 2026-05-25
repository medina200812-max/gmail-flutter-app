import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../constants/app_copy.dart';
import '../../models/email_message.dart';
import '../../providers/app_providers.dart';
import '../../utils/app_exception.dart';
import '../../widgets/email_tile.dart';
import '../../widgets/empty_state_card.dart';
import '../../widgets/gmail_bottom_nav.dart';
import '../../widgets/gmail_drawer.dart';
import '../../widgets/gmail_search_bar.dart';
import '../../widgets/offline_banner.dart';
import 'compose_email_screen.dart';
import 'email_detail_screen.dart';
import 'search_screen.dart';

class MailboxScreen extends ConsumerStatefulWidget {
  const MailboxScreen({
    super.key,
    required this.title,
    required this.currentLocation,
    this.mailbox,
    this.useStarredProvider = false,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  final String title;
  final String currentLocation;
  final MailboxType? mailbox;
  final bool useStarredProvider;
  final String emptyTitle;
  final String emptySubtitle;

  @override
  ConsumerState<MailboxScreen> createState() => _MailboxScreenState();
}

class _MailboxScreenState extends ConsumerState<MailboxScreen> {
  @override
  Widget build(BuildContext context) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final currentUserEmailLower = ref.watch(currentUserEmailLowerProvider);
    final emailRepository = ref.watch(emailRepositoryProvider);

    final messageStream =
        currentUserEmailLower == null || currentUserEmailLower.isEmpty
        ? null
        : widget.useStarredProvider
        ? emailRepository.watchStarred(currentUserEmailLower)
        : emailRepository.watchMailbox(
            ownerEmailLower: currentUserEmailLower,
            mailbox: widget.mailbox!,
          );

    Future<void> toggleStar(EmailMessage message) async {
      try {
        await ref
            .read(emailRepositoryProvider)
            .setStarred(emailId: message.id, isStarred: !message.isStarred);
      } catch (error) {
        if (!context.mounted) {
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

    Future<void> openMessage(EmailMessage message) async {
      try {
        if (!message.isRead) {
          await ref
              .read(emailRepositoryProvider)
              .markRead(emailId: message.id, isRead: true);
        }
      } catch (_) {}
      if (context.mounted) {
        context.push(
          EmailDetailScreen.pathFor(
            message.id,
            openedFromStarred: widget.useStarredProvider,
          ),
        );
      }
    }

    return Scaffold(
      key: scaffoldKey,
      drawer: GmailDrawer(currentLocation: widget.currentLocation),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(ComposeEmailScreen.routePath),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Compose'),
      ),
      bottomNavigationBar: GmailBottomNav(
        currentLocation: widget.currentLocation,
      ),
      body: SafeArea(
        child: Column(
          children: [
            GmailSearchBar(
              title: AppCopy.searchHint,
              onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
              onTap: () => context.push(SearchScreen.routePath),
            ),
            const OfflineBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  setState(() {});
                  await Future<void>.delayed(const Duration(milliseconds: 500));
                },
                child: StreamBuilder<List<EmailMessage>>(
                  stream: messageStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 96),
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Text(
                                snapshot.error.toString(),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 96),
                          Center(child: CircularProgressIndicator()),
                          SizedBox(height: 16),
                          Center(child: Text('Syncing mailbox...')),
                        ],
                      );
                    }

                    final messages = snapshot.data ?? const <EmailMessage>[];
                    if (messages.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 80),
                          const Center(child: Text('No messages')),
                          const SizedBox(height: 20),
                          EmptyStateCard(
                            icon: Icons.mail_outline_rounded,
                            title: widget.emptyTitle,
                            subtitle: widget.emptySubtitle,
                          ),
                        ],
                      );
                    }

                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: messages.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        return EmailTile(
                          message: message,
                          onTap: () => openMessage(message),
                          onStarToggle: () => toggleStar(message),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
