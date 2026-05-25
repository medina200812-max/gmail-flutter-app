import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_colors.dart';
import '../providers/app_providers.dart';

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final networkState = ref.watch(networkStatusProvider);

    return networkState.maybeWhen(
      data: (isOnline) {
        if (isOnline) {
          return const SizedBox.shrink();
        }
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4E5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.yellow.withValues(alpha: 0.32)),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.wifi_off_rounded,
                size: 18,
                color: AppColors.textPrimary,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'You are offline. Cached messages stay visible and new changes will sync when the connection returns.',
                ),
              ),
            ],
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}
