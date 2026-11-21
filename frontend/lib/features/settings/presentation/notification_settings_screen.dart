import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/section_label.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_detail_parts.dart';
import 'package:fitin_app/features/settings/application/notification_providers.dart';
import 'package:fitin_app/features/settings/data/notification_preferences.dart';

/// Pengaturan notifikasi (PRD R-1.4, belum ada frame Figma).
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final asyncPrefs = ref.watch(notificationPreferencesProvider);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.screenMargin,
            8,
            AppSpace.screenMargin,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ItemBackBar(
                label: l.profileBack.toUpperCase(),
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/profile');
                  }
                },
              ),
              const SizedBox(height: 20),
              Text(
                l.notifSettingsTitle,
                style: AppType.title.copyWith(color: AppColors.ink2),
              ),
              const SizedBox(height: 6),
              Text(
                l.notifSettingsSupport,
                style: AppType.support.copyWith(color: AppColors.support1),
              ),
              const SizedBox(height: 24),
              if (asyncPrefs.isLoading || !asyncPrefs.hasValue)
                const Padding(
                  padding: EdgeInsets.only(top: 100),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.accent1),
                  ),
                )
              else
                _SettingsCard(preferences: asyncPrefs.value!),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsCard extends ConsumerWidget {
  const _SettingsCard({required this.preferences});

  final NotificationPreferences preferences;

  void _update(WidgetRef ref, NotificationPreferences next) =>
      ref.read(notificationPreferencesProvider.notifier).setPreferences(next);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border1),
          ),
          child: Column(
            children: [
              _SwitchRow(
                key: const ValueKey('notif-outfit'),
                title: l.notifOutfit,
                detail: l.notifOutfitDetail,
                value: preferences.outfit,
                onChanged: (value) =>
                    _update(ref, preferences.copyWith(outfit: value)),
              ),
              const _RowLine(),
              _SwitchRow(
                key: const ValueKey('notif-laundry'),
                title: l.notifWash,
                detail: l.notifWashDetail,
                value: preferences.laundry,
                onChanged: (value) =>
                    _update(ref, preferences.copyWith(laundry: value)),
              ),
              const _RowLine(),
              _SwitchRow(
                key: const ValueKey('notif-weekly'),
                title: l.notifWeekly,
                detail: l.notifWeeklyDetail,
                value: preferences.weekly,
                onChanged: (value) =>
                    _update(ref, preferences.copyWith(weekly: value)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionLabel(l.notifOffline.toUpperCase(), color: AppColors.support1),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.border1),
          ),
          child: _SwitchRow(
            key: const ValueKey('notif-offline-preview'),
            title: l.notifOffline,
            detail: l.notifOfflineDetail,
            value: preferences.offlinePreview,
            onChanged: (value) =>
                _update(ref, preferences.copyWith(offlinePreview: value)),
          ),
        ),
      ],
    );
  }
}

class _RowLine extends StatelessWidget {
  const _RowLine();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: AppColors.border5);
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.title,
    required this.detail,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String detail;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.ink2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: AppType.cardDetail.copyWith(
                    fontSize: 10,
                    color: AppColors.label3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.accent1,
          ),
        ],
      ),
    );
  }
}
