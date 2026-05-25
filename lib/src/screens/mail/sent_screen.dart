import '../../models/email_message.dart';
import 'mailbox_screen.dart';

class SentScreen extends MailboxScreen {
  const SentScreen({super.key})
    : super(
        title: 'Sent',
        currentLocation: routePath,
        mailbox: MailboxType.sent,
        emptyTitle: 'Nothing sent yet',
        emptySubtitle:
            'Compose a message and it will land here immediately after sending.',
      );

  static const routeName = 'sent';
  static const routePath = '/mail/sent';
}
