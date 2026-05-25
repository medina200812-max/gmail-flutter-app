import '../utils/firestore_helpers.dart';

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.emailId,
  });

  final String id;
  final String ownerId;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final String? emailId;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'title': title,
      'body': body,
      'type': type,
      'isRead': isRead,
      'createdAt': createdAt,
      'emailId': emailId,
    };
  }

  factory AppNotificationItem.fromMap(Map<String, dynamic> map) {
    return AppNotificationItem(
      id: map['id']?.toString() ?? '',
      ownerId: map['ownerId']?.toString() ?? '',
      title: map['title']?.toString() ?? 'Notification',
      body: map['body']?.toString() ?? '',
      type: map['type']?.toString() ?? 'general',
      isRead: map['isRead'] as bool? ?? false,
      createdAt: readDateTime(map['createdAt']),
      emailId: map['emailId']?.toString(),
    );
  }
}
