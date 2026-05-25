import 'attachment_item.dart';
import '../utils/firestore_helpers.dart';

class DraftMessage {
  const DraftMessage({
    required this.id,
    required this.ownerId,
    required this.recipientEmails,
    required this.subject,
    required this.body,
    required this.attachments,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final List<String> recipientEmails;
  final String subject;
  final String body;
  final List<AttachmentItem> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isEmpty =>
      recipientEmails.isEmpty &&
      subject.trim().isEmpty &&
      body.trim().isEmpty &&
      attachments.isEmpty;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'recipientEmails': recipientEmails,
      'subject': subject,
      'body': body,
      'attachments': attachments.map((item) => item.toMap()).toList(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory DraftMessage.fromMap(Map<String, dynamic> map) {
    final attachments = (map['attachments'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(AttachmentItem.fromMap)
        .toList();

    return DraftMessage(
      id: map['id']?.toString() ?? '',
      ownerId: map['ownerId']?.toString() ?? '',
      recipientEmails: readStringList(map['recipientEmails']),
      subject: map['subject']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      attachments: attachments,
      createdAt: readDateTime(map['createdAt']),
      updatedAt: readDateTime(map['updatedAt']),
    );
  }
}
