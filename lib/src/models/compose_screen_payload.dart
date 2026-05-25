import 'draft_message.dart';
import 'email_message.dart';

class ComposeScreenPayload {
  const ComposeScreenPayload({this.draft, this.replyTo});

  final DraftMessage? draft;
  final EmailMessage? replyTo;
}
