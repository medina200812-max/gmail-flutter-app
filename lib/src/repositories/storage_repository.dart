import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../models/attachment_item.dart';
import '../utils/app_exception.dart';

class StorageRepository {
  StorageRepository(this._storage);

  final FirebaseStorage _storage;
  final Uuid _uuid = const Uuid();

  Future<String> uploadProfilePhoto({
    required String ownerId,
    required XFile file,
  }) async {
    try {
      final bytes = await file.readAsBytes();
      final extension = _fileExtension(file.name, fallback: 'jpg');
      final path = 'users/$ownerId/profile/${_uuid.v4()}.$extension';
      final ref = _storage.ref(path);

      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/$extension'),
      );

      return ref.getDownloadURL();
    } catch (_) {
      throw const AppException('Image upload failed. Please try again.');
    }
  }

  Future<AttachmentItem> uploadAttachment({
    required String ownerId,
    required XFile file,
  }) async {
    try {
      final bytes = await file.readAsBytes();
      final extension = _fileExtension(file.name, fallback: 'jpg');
      final fileId = _uuid.v4();
      final storagePath = 'users/$ownerId/attachments/$fileId.$extension';
      final ref = _storage.ref(storagePath);

      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/$extension'),
      );

      final url = await ref.getDownloadURL();

      return AttachmentItem(
        id: fileId,
        name: file.name,
        url: url,
        storagePath: storagePath,
        mimeType: 'image/$extension',
        sizeBytes: bytes.length,
        createdAt: DateTime.now(),
      );
    } catch (_) {
      throw const AppException('Attachment upload failed. Please try again.');
    }
  }

  String _fileExtension(String value, {required String fallback}) {
    final pieces = value.split('.');
    if (pieces.length < 2) {
      return fallback;
    }
    return pieces.last.toLowerCase();
  }
}
