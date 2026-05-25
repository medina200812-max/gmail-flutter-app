import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../constants/app_copy.dart';

class BrandedLogo extends StatelessWidget {
  const BrandedLogo({super.key, this.size = 82, this.showWordmark = true});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          AppAssets.gmailLogo,
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
        if (showWordmark) ...[
          const SizedBox(height: 16),
          Text(
            AppCopy.appName,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}
