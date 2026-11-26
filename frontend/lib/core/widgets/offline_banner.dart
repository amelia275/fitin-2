import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/features/settings/application/connectivity_providers.dart';
import 'package:fitin_app/features/settings/application/notification_providers.dart';

/// Banner offline di atas konten (PRD R-2.5).
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isOnlineProvider) && !ref.watch(isOfflineProvider)) {
      return const SizedBox.shrink();
    }

    final l = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: Container(
        width: double.infinity,
        color: AppColors.ink4,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
        child: Text(
          l.offlineBanner,
          textAlign: TextAlign.center,
          style: AppType.badge.copyWith(
            fontSize: 9.5,
            letterSpacing: 0,
            color: AppColors.onAccent,
          ),
        ),
      ),
    );
  }
}
