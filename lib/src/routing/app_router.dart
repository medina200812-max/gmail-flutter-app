import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/compose_screen_payload.dart';
import '../providers/app_providers.dart';
import '../screens/auth/auth_gate.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/welcome_screen.dart';
import '../screens/mail/archive_screen.dart';
import '../screens/mail/compose_email_screen.dart';
import '../screens/mail/drafts_screen.dart';
import '../screens/mail/edit_profile_screen.dart';
import '../screens/mail/email_detail_screen.dart';
import '../screens/mail/home_screen.dart';
import '../screens/mail/inbox_screen.dart';
import '../screens/mail/notifications_screen.dart';
import '../screens/mail/profile_screen.dart';
import '../screens/mail/search_screen.dart';
import '../screens/mail/sent_screen.dart';
import '../screens/mail/settings_screen.dart';
import '../screens/mail/spam_screen.dart';
import '../screens/mail/starred_emails_screen.dart';
import '../screens/mail/trash_screen.dart';
import '../screens/splash_screen.dart';

GoRouter buildBootstrapRouter() {
  return GoRouter(
    initialLocation: SplashScreen.routePath,
    routes: [
      GoRoute(
        path: SplashScreen.routePath,
        name: SplashScreen.routeName,
        builder: (context, state) => const SplashScreen(),
      ),
    ],
  );
}

GoRouter buildRouter(Ref ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final refreshListenable = GoRouterRefreshStream(
    authRepository.authStateChanges(),
  );

  const authRoutes = <String>{
    AuthGate.routePath,
    WelcomeScreen.routePath,
    LoginScreen.routePath,
    RegisterScreen.routePath,
    ForgotPasswordScreen.routePath,
  };

  return GoRouter(
    initialLocation: AuthGate.routePath,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final user = authRepository.currentUser;
      final location = state.matchedLocation;
      final isAuthRoute = authRoutes.contains(location);

      if (user == null) {
        return isAuthRoute ? null : AuthGate.routePath;
      }

      if (isAuthRoute && location != AuthGate.routePath) {
        return InboxScreen.routePath;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AuthGate.routePath,
        name: AuthGate.routeName,
        builder: (context, state) => const AuthGate(),
      ),
      GoRoute(
        path: WelcomeScreen.routePath,
        name: WelcomeScreen.routeName,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: LoginScreen.routePath,
        name: LoginScreen.routeName,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RegisterScreen.routePath,
        name: RegisterScreen.routeName,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: ForgotPasswordScreen.routePath,
        name: ForgotPasswordScreen.routeName,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: InboxScreen.routePath,
        name: InboxScreen.routeName,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: EmailDetailScreen.routePath,
        name: EmailDetailScreen.routeName,
        builder: (context, state) {
          final emailId = state.pathParameters['emailId'] ?? '';
          final openedFromStarred =
              state.uri.queryParameters['from'] == 'starred';
          return EmailDetailScreen(
            emailId: emailId,
            openedFromStarred: openedFromStarred,
          );
        },
      ),
      GoRoute(
        path: ComposeEmailScreen.routePath,
        name: ComposeEmailScreen.routeName,
        builder: (context, state) {
          final payload = state.extra is ComposeScreenPayload
              ? state.extra! as ComposeScreenPayload
              : const ComposeScreenPayload();
          return ComposeEmailScreen(payload: payload);
        },
      ),
      GoRoute(
        path: SentScreen.routePath,
        name: SentScreen.routeName,
        builder: (context, state) => const SentScreen(),
      ),
      GoRoute(
        path: DraftsScreen.routePath,
        name: DraftsScreen.routeName,
        builder: (context, state) => const DraftsScreen(),
      ),
      GoRoute(
        path: SpamScreen.routePath,
        name: SpamScreen.routeName,
        builder: (context, state) => const SpamScreen(),
      ),
      GoRoute(
        path: TrashScreen.routePath,
        name: TrashScreen.routeName,
        builder: (context, state) => const TrashScreen(),
      ),
      GoRoute(
        path: SearchScreen.routePath,
        name: SearchScreen.routeName,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: ProfileScreen.routePath,
        name: ProfileScreen.routeName,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: SettingsScreen.routePath,
        name: SettingsScreen.routeName,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: EditProfileScreen.routePath,
        name: EditProfileScreen.routeName,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: NotificationsScreen.routePath,
        name: NotificationsScreen.routeName,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: StarredEmailsScreen.routePath,
        name: StarredEmailsScreen.routeName,
        builder: (context, state) => const StarredEmailsScreen(),
      ),
      GoRoute(
        path: ArchiveScreen.routePath,
        name: ArchiveScreen.routeName,
        builder: (context, state) => const ArchiveScreen(),
      ),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
