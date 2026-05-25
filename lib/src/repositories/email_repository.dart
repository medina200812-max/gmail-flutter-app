import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../models/app_notification_item.dart';
import '../models/attachment_item.dart';
import '../models/draft_message.dart';
import '../models/email_message.dart';
import '../models/user_profile.dart';
import '../utils/app_exception.dart';
import '../utils/firestore_helpers.dart';

class SendEmailResult {
  const SendEmailResult({
    required this.deliveredCount,
    required this.externalRecipientCount,
  });

  final int deliveredCount;
  final int externalRecipientCount;
}

class EmailRepository {
  EmailRepository(this._firestore);

  final FirebaseFirestore _firestore;
  final Uuid _uuid = const Uuid();
  static const Duration _streamTimeout = Duration(seconds: 15);

  Stream<List<EmailMessage>> watchMailbox({
    required String ownerEmailLower,
    required MailboxType mailbox,
  }) {
    return _watchEmailQuery(
      _firestore
          .collection('emails')
          .where('ownerEmailLower', isEqualTo: ownerEmailLower),
      loadingLabel: '${mailbox.title} mailbox',
      filter: (messages) => _sortMessages(
        messages.where((message) => message.mailbox == mailbox).toList(),
      ),
    );
  }

  Stream<List<EmailMessage>> watchStarred(String ownerEmailLower) {
    return _watchEmailQuery(
      _firestore
          .collection('emails')
          .where('ownerEmailLower', isEqualTo: ownerEmailLower),
      loadingLabel: 'Starred messages',
      filter: (messages) => _sortMessages(
        messages.where((message) => message.isStarred).toList(),
      ),
    );
  }

  Stream<List<EmailMessage>> watchAllSearchable(String ownerEmailLower) {
    return _watchEmailQuery(
      _firestore
          .collection('emails')
          .where('ownerEmailLower', isEqualTo: ownerEmailLower),
      loadingLabel: 'Search results',
      filter: _sortMessages,
    );
  }

  Stream<EmailMessage?> watchEmailById(String ownerEmailLower, String emailId) {
    return _firestore
        .collection('emails')
        .doc(emailId)
        .snapshots()
        .timeout(
          _streamTimeout,
          onTimeout: (sink) => sink.addError(
            const AppException(
              'Email details are taking too long to load. Check Firestore rules, indexes, and your network connection.',
            ),
          ),
        )
        .map((snapshot) {
          final data = snapshot.data();
          if (data == null) {
            return null;
          }
          final message = EmailMessage.fromMap({'id': snapshot.id, ...data});
          if (message.ownerEmailLower != ownerEmailLower) {
            return null;
          }
          return message;
        })
        .transform(
          StreamTransformer<EmailMessage?, EmailMessage?>.fromHandlers(
            handleError: (error, stackTrace, sink) {
              sink.addError(
                AppException(_mapStreamError(error, 'email details')),
                stackTrace,
              );
            },
          ),
        );
  }

  Stream<List<DraftMessage>> watchDrafts(String ownerId) {
    return _firestore
        .collection('emails') // Бұрын 'drafts' болған, қазір 'emails' болды
        .where('ownerId', isEqualTo: ownerId)
        .where(
          'mailbox',
          isEqualTo: 'draft',
        ) // 'draft' күйіндегі хаттарды аламыз
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .timeout(
          _streamTimeout,
          onTimeout: (sink) => sink.addError(
            const AppException(
              'Draft sync is taking too long. Check Firestore rules, indexes, and your network connection.',
            ),
          ),
        )
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DraftMessage.fromMap({'id': doc.id, ...doc.data()}))
              .toList(),
        )
        .transform(
          StreamTransformer<
            List<DraftMessage>,
            List<DraftMessage>
          >.fromHandlers(
            handleError: (error, stackTrace, sink) {
              sink.addError(
                AppException(_mapStreamError(error, 'drafts')),
                stackTrace,
              );
            },
          ),
        );
  }

  Stream<List<AppNotificationItem>> watchNotifications(String ownerId) {
    return _firestore
        .collection('notifications')
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .timeout(
          _streamTimeout,
          onTimeout: (sink) => sink.addError(
            const AppException(
              'Notifications are taking too long to load. Check Firestore rules, indexes, and your network connection.',
            ),
          ),
        )
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppNotificationItem.fromMap(doc.data()))
              .toList(),
        )
        .transform(
          StreamTransformer<
            List<AppNotificationItem>,
            List<AppNotificationItem>
          >.fromHandlers(
            handleError: (error, stackTrace, sink) {
              sink.addError(
                AppException(_mapStreamError(error, 'notifications')),
                stackTrace,
              );
            },
          ),
        );
  }

  Stream<List<EmailMessage>> _watchEmailQuery(
    Query<Map<String, dynamic>> query, {
    required String loadingLabel,
    List<EmailMessage> Function(List<EmailMessage> messages)? filter,
  }) {
    return query
        .snapshots()
        .timeout(
          _streamTimeout,
          onTimeout: (sink) => sink.addError(
            AppException(
              '$loadingLabel are taking too long to load. Check Firestore rules, indexes, and your network connection.',
            ),
          ),
        )
        .map((snapshot) {
          final messages = snapshot.docs
              .map((doc) => EmailMessage.fromMap({'id': doc.id, ...doc.data()}))
              .toList();
          return filter == null ? messages : filter(messages);
        })
        .transform(
          StreamTransformer<
            List<EmailMessage>,
            List<EmailMessage>
          >.fromHandlers(
            handleError: (error, stackTrace, sink) {
              sink.addError(
                AppException(_mapStreamError(error, loadingLabel)),
                stackTrace,
              );
            },
          ),
        );
  }

  List<EmailMessage> _sortMessages(List<EmailMessage> messages) {
    messages.sort((left, right) => right.updatedAt.compareTo(left.updatedAt));
    return messages;
  }

  String _mapStreamError(Object error, String loadingLabel) {
    if (error is AppException) {
      return error.message;
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'failed-precondition':
          return 'Firestore needs an index before $loadingLabel can load. Open Firebase Console > Firestore Database > Indexes and build the suggested composite index.';
        case 'permission-denied':
          return 'Firestore blocked the $loadingLabel query. Check your development security rules and confirm the signed-in user can read these documents.';
        case 'unavailable':
          return 'Firestore is unavailable right now. Check your internet connection and confirm Firestore is enabled for this Firebase project.';
        case 'unauthenticated':
          return 'Your session expired before $loadingLabel could load. Sign in again and retry.';
      }
      return error.message ??
          'Firestore returned an unexpected error while loading $loadingLabel.';
    }
    return 'Unable to load $loadingLabel right now. Please try again.';
  }

  Future<SendEmailResult> sendEmail({
    required UserProfile sender,
    required List<String> recipients,
    required String subject,
    required String body,
    required List<AttachmentItem> attachments,
    DraftMessage? draft,
  }) async {
    final normalizedRecipients = recipients
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList();
    if (normalizedRecipients.isEmpty) {
      throw const AppException('Add at least one recipient before sending.');
    }
    if (subject.trim().isEmpty && body.trim().isEmpty) {
      throw const AppException('Write a subject or a message before sending.');
    }

    try {
      final batch = _firestore.batch();
      final threadId = _uuid.v4();
      final now = DateTime.now();
      var deliveredCount = 0;

      final sentMessage = EmailMessage(
        id: _uuid.v4(),
        threadId: threadId,
        ownerId: sender.uid,
        ownerEmailLower: sender.emailLower,
        senderId: sender.uid,
        senderName: sender.displayName,
        senderEmail: sender.email,
        recipientEmails: normalizedRecipients,
        recipientNames: normalizedRecipients
            .map((email) => email.split('@')[0])
            .toList(),
        subject: subject.trim(),
        body: body.trim(),
        preview: buildPreview(body),
        mailbox: MailboxType.sent,
        previousMailbox: MailboxType.sent,
        isRead: true,
        isStarred: false,
        hasAttachments: attachments.isNotEmpty,
        isArchived: false,
        isSpam: false,
        isTrash: false,
        attachments: attachments,
        sentAt: now,
        updatedAt: now,
      );

      final sentRef = _firestore.collection('emails').doc(sentMessage.id);
      batch.set(sentRef, sentMessage.toMap());

      for (final recipientEmail in normalizedRecipients) {
        final recipientEmailLower = recipientEmail.toLowerCase();
        QuerySnapshot<Map<String, dynamic>>? recipientQuery;
        try {
          recipientQuery = await _firestore
              .collection('users')
              .where('emailLower', isEqualTo: recipientEmailLower)
              .limit(1)
              .get();
        } catch (_) {
          recipientQuery = null;
        }
        final recipientData =
            recipientQuery == null || recipientQuery.docs.isEmpty
            ? null
            : recipientQuery.docs.first.data();
        final recipientId =
            recipientData?['uid']?.toString() ??
            (recipientQuery == null || recipientQuery.docs.isEmpty
                ? ''
                : recipientQuery.docs.first.id);
        final recipientName =
            recipientData?['displayName']?.toString() ??
            recipientEmail.split('@').first;

        final inboxMessage = EmailMessage(
          id: _uuid.v4(),
          threadId: threadId,
          ownerId: recipientId,
          ownerEmailLower: recipientEmailLower,
          senderId: sender.uid,
          senderName: sender.displayName,
          senderEmail: sender.email,
          recipientEmails: normalizedRecipients,
          recipientNames: [recipientName],
          subject: subject.trim(),
          body: body.trim(),
          preview: buildPreview(body),
          mailbox: MailboxType.inbox,
          previousMailbox: MailboxType.inbox,
          isRead: false,
          isStarred: false,
          hasAttachments: attachments.isNotEmpty,
          isArchived: false,
          isSpam: false,
          isTrash: false,
          attachments: attachments,
          sentAt: now,
          updatedAt: now,
        );

        final inboxRef = _firestore.collection('emails').doc(inboxMessage.id);
        batch.set(inboxRef, inboxMessage.toMap());

        if (recipientId.isNotEmpty) {
          final notification = AppNotificationItem(
            id: _uuid.v4(),
            ownerId: recipientId,
            title: 'New email from ${sender.displayName}',
            body: subject.trim().isEmpty ? buildPreview(body) : subject.trim(),
            type: 'email',
            isRead: false,
            createdAt: now,
            emailId: inboxMessage.id,
          );

          final notificationRef = _firestore
              .collection('notifications')
              .doc(notification.id);
          batch.set(notificationRef, notification.toMap());
        }
        deliveredCount += 1;
      }

      final senderNotification = AppNotificationItem(
        id: _uuid.v4(),
        ownerId: sender.uid,
        title: 'Message sent',
        body: subject.trim().isEmpty ? buildPreview(body) : subject.trim(),
        type: 'sent',
        isRead: false,
        createdAt: now,
        emailId: sentMessage.id,
      );
      batch.set(
        _firestore.collection('notifications').doc(senderNotification.id),
        senderNotification.toMap(),
      );

      if (draft != null && draft.id.isNotEmpty) {
        batch.delete(_firestore.collection('drafts').doc(draft.id));
      }

      await batch.commit();

      return SendEmailResult(
        deliveredCount: deliveredCount,
        externalRecipientCount: normalizedRecipients.length - deliveredCount,
      );
    } catch (error) {
      if (error is AppException) {
        rethrow;
      }
      throw const AppException('Unable to send this email right now.');
    }
  }

  Future<String?> saveDraft({
    required String ownerId,
    required List<String> recipients,
    required String subject,
    required String body,
    required List<AttachmentItem> attachments,
    String? draftId,
  }) async {
    final draft = DraftMessage(
      id: draftId?.isNotEmpty == true ? draftId! : _uuid.v4(),
      ownerId: ownerId,
      recipientEmails: recipients
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
      subject: subject.trim(),
      body: body.trim(),
      attachments: attachments,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (draft.isEmpty) {
      if (draftId != null && draftId.isNotEmpty) {
        await deleteDraft(draftId);
      }
      return null;
    }

    try {
      await _firestore
          .collection('drafts')
          .doc(draft.id)
          .set(draft.toMap(), SetOptions(merge: true));
      return draft.id;
    } catch (_) {
      throw const AppException('Unable to save the draft right now.');
    }
  }

  Future<void> deleteDraft(String draftId) async {
    try {
      await _firestore.collection('drafts').doc(draftId).delete();
    } catch (_) {
      throw const AppException('Unable to delete the draft right now.');
    }
  }

  Future<void> setStarred({
    required String emailId,
    required bool isStarred,
  }) async {
    try {
      await _firestore.collection('emails').doc(emailId).set({
        'isStarred': isStarred,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      throw const AppException('Unable to update the star state right now.');
    }
  }

  Future<void> markRead({required String emailId, required bool isRead}) async {
    try {
      await _firestore.collection('emails').doc(emailId).set({
        'isRead': isRead,
        'updatedAt': DateTime.now(),
      }, SetOptions(merge: true));
    } catch (_) {
      throw const AppException('Unable to update the read state right now.');
    }
  }

  Future<void> moveEmail({
    required EmailMessage message,
    required MailboxType destination,
  }) async {
    try {
      await _firestore.collection('emails').doc(message.id).set({
        'mailbox': destination.value,
        'previousMailbox':
            destination == MailboxType.trash ||
                destination == MailboxType.spam ||
                destination == MailboxType.archive
            ? message.mailbox.value
            : destination.value,
        'isArchived': destination == MailboxType.archive,
        'isSpam': destination == MailboxType.spam,
        'isTrash': destination == MailboxType.trash,
        'updatedAt': DateTime.now(),
      }, SetOptions(merge: true));
    } catch (_) {
      throw const AppException('Unable to move this email right now.');
    }
  }

  Future<void> restoreEmail(EmailMessage message) async {
    final restoredMailbox = message.previousMailbox == MailboxType.trash
        ? MailboxType.inbox
        : message.previousMailbox;

    try {
      await _firestore.collection('emails').doc(message.id).set({
        'mailbox': restoredMailbox.value,
        'isArchived': restoredMailbox == MailboxType.archive,
        'isSpam': restoredMailbox == MailboxType.spam,
        'isTrash': restoredMailbox == MailboxType.trash,
        'updatedAt': DateTime.now(),
      }, SetOptions(merge: true));
    } catch (_) {
      throw const AppException('Unable to restore this email right now.');
    }
  }

  Future<void> markNotificationRead({
    required String notificationId,
    required bool isRead,
  }) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).set({
        'isRead': isRead,
      }, SetOptions(merge: true));
    } catch (_) {
      throw const AppException('Unable to update this notification right now.');
    }
  }
}
