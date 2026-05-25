import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/compose_screen_payload.dart';
import '../../models/draft_message.dart';
import '../../providers/app_providers.dart';
import '../../utils/firestore_helpers.dart';
import '../../widgets/async_state_builder.dart';
import '../../widgets/empty_state_card.dart';
import '../../widgets/gmail_bottom_nav.dart';
import '../../widgets/gmail_drawer.dart';
import '../../widgets/gmail_search_bar.dart';
import '../../widgets/offline_banner.dart';
import 'compose_email_screen.dart';
import 'search_screen.dart';

class DraftsScreen extends ConsumerWidget {
  const DraftsScreen({super.key});

  static const routeName = 'drafts';
  static const routePath = '/mail/drafts';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final drafts = ref.watch(draftsProvider);

    return Scaffold(
      key: scaffoldKey,
      drawer: const GmailDrawer(currentLocation: routePath),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(ComposeEmailScreen.routePath),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Compose'),
      ),
      bottomNavigationBar: const GmailBottomNav(currentLocation: routePath),
      body: SafeArea(
        child: Column(
          children: [
            GmailSearchBar(
              title: 'Search drafts',
              onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
              onTap: () => context.push(SearchScreen.routePath),
            ),
            const OfflineBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  Text('Drafts', style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(draftsProvider);
                  await Future<void>.delayed(const Duration(milliseconds: 500));
                },
                child: AsyncStateBuilder<List<DraftMessage>>(
                  value: drafts,
                  loadingMessage: 'Loading drafts...',
                  data: (items) {
                    if (items.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 80),
                          EmptyStateCard(
                            icon: Icons.note_alt_outlined,
                            title: 'No saved drafts',
                            subtitle:
                                'Incomplete messages will appear here automatically when you go back from compose.',
                          ),
                        ],
                      );
                    }

                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final draft = items[index];
                        final recipients = draft.recipientEmails.isEmpty
                            ? 'Draft'
                            : draft.recipientEmails.join(', ');
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 4,
                          ),
                          leading: const CircleAvatar(
                            child: Icon(Icons.description_outlined),
                          ),
                          title: Text(
                            draft.subject.trim().isEmpty
                                ? '(no subject)'
                                : draft.subject.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '$recipients • ${buildPreview(draft.body)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(formatMessageDate(draft.updatedAt)),
                          onTap: () => context.push(
                            ComposeEmailScreen.routePath,
                            extra: ComposeScreenPayload(draft: draft),
                          ),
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
