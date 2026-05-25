import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_colors.dart';
import '../constants/app_copy.dart';
import '../providers/app_providers.dart';
import '../widgets/branded_logo.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  static const routeName = 'splash';
  static const routePath = '/splash';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bootstrap = ref.watch(firebaseBootstrapProvider);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const BrandedLogo(size: 108),
                      const SizedBox(height: 28),
                      Text(
                        AppCopy.appName,
                        style: theme.textTheme.headlineLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Flutter + Firebase email experience with real-time sync and Gmail-inspired polish.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 30),
                      if (bootstrap.isReady) ...[
                        const SizedBox(
                          width: 220,
                          child: LinearProgressIndicator(
                            minHeight: 6,
                            borderRadius: BorderRadius.all(Radius.circular(99)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Preparing your mailbox...',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ] else ...[
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.settings_suggest_rounded,
                                  size: 44,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  AppCopy.firebaseSetupTitle,
                                  style: theme.textTheme.titleMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  AppCopy.firebaseSetupBody,
                                  style: theme.textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                                if (bootstrap.errorMessage != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    bootstrap.errorMessage!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
