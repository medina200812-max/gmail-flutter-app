import '../utils/firestore_helpers.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.emailLower,
    required this.createdAt,
    required this.updatedAt,
    this.photoUrl,
    this.bio = '',
    this.notificationsEnabled = true,
    this.signatureEnabled = true,
    this.syncOnlyOnWifi = false,
  });

  final String uid;
  final String displayName;
  final String email;
  final String emailLower;
  final String? photoUrl;
  final String bio;
  final bool notificationsEnabled;
  final bool signatureEnabled;
  final bool syncOnlyOnWifi;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile copyWith({
    String? displayName,
    String? email,
    String? emailLower,
    String? photoUrl,
    String? bio,
    bool? notificationsEnabled,
    bool? signatureEnabled,
    bool? syncOnlyOnWifi,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      emailLower: emailLower ?? this.emailLower,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      signatureEnabled: signatureEnabled ?? this.signatureEnabled,
      syncOnlyOnWifi: syncOnlyOnWifi ?? this.syncOnlyOnWifi,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'emailLower': emailLower,
      'photoUrl': photoUrl,
      'bio': bio,
      'notificationsEnabled': notificationsEnabled,
      'signatureEnabled': signatureEnabled,
      'syncOnlyOnWifi': syncOnlyOnWifi,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid']?.toString() ?? '',
      displayName: map['displayName']?.toString() ?? 'Gmail User',
      email: map['email']?.toString() ?? '',
      emailLower: map['emailLower']?.toString() ?? '',
      photoUrl: map['photoUrl']?.toString(),
      bio: map['bio']?.toString() ?? '',
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      signatureEnabled: map['signatureEnabled'] as bool? ?? true,
      syncOnlyOnWifi: map['syncOnlyOnWifi'] as bool? ?? false,
      createdAt: readDateTime(map['createdAt']),
      updatedAt: readDateTime(map['updatedAt']),
    );
  }
}
