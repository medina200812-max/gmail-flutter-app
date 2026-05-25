import '../../models/email_message.dart';
import 'mailbox_screen.dart';

class ArchiveScreen extends MailboxScreen {
  const ArchiveScreen({super.key})
    : super(
        title: 'Archive',
        currentLocation: routePath,
        mailbox: MailboxType.archive,
        emptyTitle: 'Archive is empty',
        emptySubtitle:
            'Archived conversations are stored here and can be restored at any time.',
      );

  static const routeName = 'archive';
  static const routePath = '/mail/archive';
}
