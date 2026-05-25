import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/app_notification_item.dart';
import '../models/draft_message.dart';
import '../models/email_message.dart';
import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';
import '../repositories/email_repository.dart';
import '../repositories/storage_repository.dart';
import '../repositories/user_repository.dart';
import '../routing/app_router.dart';
import '../services/connectivity_service.dart';
import '../services/firebase_bootstrap.dart';

final firebaseBootstrapProvider = Provider<FirebaseBootstrapResult>(
  (ref) => FirebaseBootstrapResult(isReady: Firebase.apps.isNotEmpty),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light;

  void setThemeMode(ThemeMode mode) {
    state = mode;
  }

  void setDarkMode(bool isDark) {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);
final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);
final firebaseStorageProvider = Provider<FirebaseStorage>(
  (ref) => FirebaseStorage.instance,
);

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    auth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firestoreProvider),
  ),
);

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(firestoreProvider)),
);

final storageRepositoryProvider = Provider<StorageRepository>(
  (ref) => StorageRepository(ref.watch(firebaseStorageProvider)),
);

final emailRepositoryProvider = Provider<EmailRepository>(
  (ref) => EmailRepository(ref.watch(firestoreProvider)),
);

final authStateChangesProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

final currentUserProvider = Provider<User?>((ref) {
  ref.watch(authStateChangesProvider);
  return ref.watch(authRepositoryProvider).currentUser;
});

final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(currentUserProvider)?.uid;
});

final currentUserEmailLowerProvider = Provider<String?>((ref) {
  final email = ref.watch(currentUserProvider)?.email?.trim().toLowerCase();
  if (email == null || email.isEmpty) {
    return null;
  }
  return email;
});

final currentUserProfileProvider = StreamProvider<UserProfile?>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null || uid.isEmpty) {
    return Stream.value(null);
  }
  return ref.watch(userRepositoryProvider).watchProfile(uid);
});

final networkStatusProvider = StreamProvider<bool>(
  (ref) => ref.watch(connectivityServiceProvider).watchStatus(),
);

final mailboxProvider = StreamProvider.family<List<EmailMessage>, MailboxType>((
  ref,
  mailbox,
) {
  final ownerEmailLower = ref.watch(currentUserEmailLowerProvider);
  if (ownerEmailLower == null || ownerEmailLower.isEmpty) {
    return Stream.value(const []);
  }
  return ref
      .watch(emailRepositoryProvider)
      .watchMailbox(ownerEmailLower: ownerEmailLower, mailbox: mailbox);
});

final starredEmailsProvider = StreamProvider<List<EmailMessage>>((ref) {
  final ownerEmailLower = ref.watch(currentUserEmailLowerProvider);
  if (ownerEmailLower == null || ownerEmailLower.isEmpty) {
    return Stream.value(const []);
  }

  return ref.watch(emailRepositoryProvider).watchStarred(ownerEmailLower);
});

final searchableEmailsProvider = StreamProvider<List<EmailMessage>>((ref) {
  final ownerEmailLower = ref.watch(currentUserEmailLowerProvider);
  if (ownerEmailLower == null || ownerEmailLower.isEmpty) {
    return Stream.value(const []);
  }
  return ref.watch(emailRepositoryProvider).watchAllSearchable(ownerEmailLower);
});

final emailByIdProvider = StreamProvider.family<EmailMessage?, String>((
  ref,
  emailId,
) {
  final ownerEmailLower = ref.watch(currentUserEmailLowerProvider);
  if (ownerEmailLower == null || ownerEmailLower.isEmpty) {
    return Stream.value(null);
  }
  return ref
      .watch(emailRepositoryProvider)
      .watchEmailById(ownerEmailLower, emailId);
});

final draftsProvider = StreamProvider<List<DraftMessage>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null || uid.isEmpty) {
    return Stream.value(const []);
  }
  return ref.watch(emailRepositoryProvider).watchDrafts(uid);
});

final notificationsProvider = StreamProvider<List<AppNotificationItem>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null || uid.isEmpty) {
    return Stream.value(const []);
  }
  return ref.watch(emailRepositoryProvider).watchNotifications(uid);
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final bootstrap = ref.watch(firebaseBootstrapProvider);
  if (!bootstrap.isReady) {
    return buildBootstrapRouter();
  }
  return buildRouter(ref);
});
