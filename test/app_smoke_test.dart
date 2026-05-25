import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gmail/src/app.dart';
import 'package:gmail/src/providers/app_providers.dart';
import 'package:gmail/src/services/firebase_bootstrap.dart';

void main() {
  testWidgets('shows splash fallback when Firebase is not configured', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firebaseBootstrapProvider.overrideWithValue(
            const FirebaseBootstrapResult(
              isReady: false,
              errorMessage: 'Missing Firebase configuration',
            ),
          ),
        ],
        child: const GmailApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Gmail'), findsWidgets);
    expect(find.text('Firebase needs one last step'), findsOneWidget);
  });
}
