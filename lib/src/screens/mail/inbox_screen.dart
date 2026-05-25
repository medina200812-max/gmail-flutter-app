import '../../models/email_message.dart';
import 'mailbox_screen.dart';

class InboxScreen extends MailboxScreen {
  const InboxScreen({super.key})
    : super(
        title: 'Primary',
        currentLocation: routePath,
        mailbox: MailboxType.inbox,
        emptyTitle: 'Your inbox is fresh',
        emptySubtitle:
            'New messages sent to this account will appear here in real time.',
      );

  static const routeName = 'inbox';
  static const routePath = '/mail/inbox';
}
