import '../../models/email_message.dart';
import 'mailbox_screen.dart';

class SpamScreen extends MailboxScreen {
  const SpamScreen({super.key})
    : super(
        title: 'Spam',
        currentLocation: routePath,
        mailbox: MailboxType.spam,
        emptyTitle: 'Spam is empty',
        emptySubtitle: 'Messages you report as spam will move here.',
      );

  static const routeName = 'spam';
  static const routePath = '/mail/spam';
}
