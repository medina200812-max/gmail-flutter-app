import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/mail/inbox_screen.dart';
import '../screens/mail/notifications_screen.dart';
import '../screens/mail/profile_screen.dart';
import '../screens/mail/starred_emails_screen.dart';

class GmailBottomNav extends StatelessWidget {
  const GmailBottomNav({super.key, required this.currentLocation});

  final String currentLocation;

  int get currentIndex {
    if (currentLocation.startsWith(StarredEmailsScreen.routePath)) {
      return 1;
    }
    if (currentLocation.startsWith(NotificationsScreen.routePath)) {
      return 2;
    }
    if (currentLocation.startsWith(ProfileScreen.routePath)) {
      return 3;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            context.go(InboxScreen.routePath);
          case 1:
            context.go(StarredEmailsScreen.routePath);
          case 2:
            context.go(NotificationsScreen.routePath);
          case 3:
            context.go(ProfileScreen.routePath);
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.inbox_outlined),
          selectedIcon: Icon(Icons.inbox_rounded),
          label: 'Mail',
        ),
        NavigationDestination(
          icon: Icon(Icons.star_outline_rounded),
          selectedIcon: Icon(Icons.star_rounded),
          label: 'Starred',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_none_rounded),
          selectedIcon: Icon(Icons.notifications_rounded),
          label: 'Updates',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ],
    );
  }
}
