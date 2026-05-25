import '../utils/firestore_helpers.dart';

class AttachmentItem {
  const AttachmentItem({
    required this.id,
    required this.name,
    required this.url,
    required this.storagePath,
    required this.mimeType,
    required this.sizeBytes,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String url;
  final String storagePath;
  final String mimeType;
  final int sizeBytes;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'url': url,
      'storagePath': storagePath,
      'mimeType': mimeType,
      'sizeBytes': sizeBytes,
      'createdAt': createdAt,
    };
  }

  factory AttachmentItem.fromMap(Map<String, dynamic> map) {
    return AttachmentItem(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? 'Attachment',
      url: map['url']?.toString() ?? '',
      storagePath: map['storagePath']?.toString() ?? '',
      mimeType: map['mimeType']?.toString() ?? 'image/jpeg',
      sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
      createdAt: readDateTime(map['createdAt']),
    );
  }
}
