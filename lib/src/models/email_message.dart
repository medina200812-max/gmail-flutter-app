import 'attachment_item.dart';
import '../utils/firestore_helpers.dart';

enum MailboxType { inbox, sent, archive, spam, trash }

extension MailboxTypeX on MailboxType {
  String get value => switch (this) {
    MailboxType.inbox => 'inbox',
    MailboxType.sent => 'sent',
    MailboxType.archive => 'archive',
    MailboxType.spam => 'spam',
    MailboxType.trash => 'trash',
  };

  String get title => switch (this) {
    MailboxType.inbox => 'Inbox',
    MailboxType.sent => 'Sent',
    MailboxType.archive => 'Archive',
    MailboxType.spam => 'Spam',
    MailboxType.trash => 'Trash',
  };

  static MailboxType fromValue(String value) {
    return MailboxType.values.firstWhere(
      (item) => item.value == value,
      orElse: () => MailboxType.inbox,
    );
  }
}

class EmailMessage {
  const EmailMessage({
    required this.id,
    required this.threadId,
    required this.ownerId,
    required this.ownerEmailLower,
    required this.senderId,
    required this.senderName,
    required this.senderEmail,
    required this.recipientEmails,
    required this.recipientNames,
    required this.subject,
    required this.body,
    required this.preview,
    required this.mailbox,
    required this.previousMailbox,
    required this.isRead,
    required this.isStarred,
    required this.hasAttachments,
    required this.isArchived,
    required this.isSpam,
    required this.isTrash,
    required this.attachments,
    required this.sentAt,
    required this.updatedAt,
  });

  final String id;
  final String threadId;
  final String ownerId;
  final String ownerEmailLower;
  final String senderId;
  final String senderName;
  final String senderEmail;
  final List<String> recipientEmails;
  final List<String> recipientNames;
  final String subject;
  final String body;
  final String preview;
  final MailboxType mailbox;
  final MailboxType previousMailbox;
  final bool isRead;
  final bool isStarred;
  final bool hasAttachments;
  final bool isArchived;
  final bool isSpam;
  final bool isTrash;
  final List<AttachmentItem> attachments;
  final DateTime sentAt;
  final DateTime updatedAt;

  bool get isSent => mailbox == MailboxType.sent;

  String get primaryTitle =>
      subject.trim().isEmpty ? '(no subject)' : subject.trim();

  EmailMessage copyWith({
    MailboxType? mailbox,
    MailboxType? previousMailbox,
    bool? isRead,
    bool? isStarred,
    bool? isArchived,
    bool? isSpam,
    bool? isTrash,
    DateTime? updatedAt,
  }) {
    return EmailMessage(
      id: id,
      threadId: threadId,
      ownerId: ownerId,
      ownerEmailLower: ownerEmailLower,
      senderId: senderId,
      senderName: senderName,
      senderEmail: senderEmail,
      recipientEmails: recipientEmails,
      recipientNames: recipientNames,
      subject: subject,
      body: body,
      preview: preview,
      mailbox: mailbox ?? this.mailbox,
      previousMailbox: previousMailbox ?? this.previousMailbox,
      isRead: isRead ?? this.isRead,
      isStarred: isStarred ?? this.isStarred,
      hasAttachments: hasAttachments,
      isArchived: isArchived ?? this.isArchived,
      isSpam: isSpam ?? this.isSpam,
      isTrash: isTrash ?? this.isTrash,
      attachments: attachments,
      sentAt: sentAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'threadId': threadId,
      'ownerId': ownerId,
      'ownerEmailLower': ownerEmailLower,
      'senderId': senderId,
      'senderName': senderName,
      'senderEmail': senderEmail,
      'recipientEmails': recipientEmails,
      'recipientNames': recipientNames,
      'subject': subject,
      'body': body,
      'preview': preview,
      'mailbox': mailbox.value,
      'previousMailbox': previousMailbox.value,
      'isRead': isRead,
      'isStarred': isStarred,
      'hasAttachments': hasAttachments,
      'isArchived': isArchived,
      'isSpam': isSpam,
      'isTrash': isTrash,
      'attachments': attachments.map((item) => item.toMap()).toList(),
      'sentAt': sentAt,
      'updatedAt': updatedAt,
    };
  }

  factory EmailMessage.fromMap(Map<String, dynamic> map) {
    final attachments = (map['attachments'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(AttachmentItem.fromMap)
        .toList();

    return EmailMessage(
      id: map['id']?.toString() ?? '',
      threadId: map['threadId']?.toString() ?? '',
      ownerId: map['ownerId']?.toString() ?? '',
      ownerEmailLower: map['ownerEmailLower']?.toString() ?? '',
      senderId: map['senderId']?.toString() ?? '',
      senderName: map['senderName']?.toString() ?? 'Unknown sender',
      senderEmail: map['senderEmail']?.toString() ?? '',
      recipientEmails: readStringList(map['recipientEmails']),
      recipientNames: readStringList(map['recipientNames']),
      subject: map['subject']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      preview: map['preview']?.toString() ?? '',
      mailbox: MailboxTypeX.fromValue(map['mailbox']?.toString() ?? 'inbox'),
      previousMailbox: MailboxTypeX.fromValue(
        map['previousMailbox']?.toString() ?? 'inbox',
      ),
      isRead: map['isRead'] as bool? ?? false,
      isStarred: map['isStarred'] as bool? ?? false,
      hasAttachments: map['hasAttachments'] as bool? ?? attachments.isNotEmpty,
      isArchived: map['isArchived'] as bool? ?? false,
      isSpam: map['isSpam'] as bool? ?? false,
      isTrash: map['isTrash'] as bool? ?? false,
      attachments: attachments,
      sentAt: readDateTime(map['sentAt']),
      updatedAt: readDateTime(map['updatedAt']),
    );
  }
}
