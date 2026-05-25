import '../../models/email_message.dart';
import 'mailbox_screen.dart';

class TrashScreen extends MailboxScreen {
  const TrashScreen({super.key})
    : super(
        title: 'Trash',
        currentLocation: routePath,
        mailbox: MailboxType.trash,
        emptyTitle: 'Trash is clear',
        emptySubtitle:
            'Deleted emails stay here until you restore them or clear them permanently in Firebase.',
      );

  static const routeName = 'trash';
  static const routePath = '/mail/trash';
}
