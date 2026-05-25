import 'mailbox_screen.dart';

class StarredEmailsScreen extends MailboxScreen {
  const StarredEmailsScreen({super.key})
    : super(
        title: 'Starred',
        currentLocation: routePath,
        useStarredProvider: true,
        emptyTitle: 'No starred emails',
        emptySubtitle: 'Tap the star icon on any message to keep it close.',
      );

  static const routeName = 'starred';
  static const routePath = '/mail/starred';
}
