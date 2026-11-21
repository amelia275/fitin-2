import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/core/widgets/secondary_button.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_detail_parts.dart';

/// Konfirmasi cuci (belum ada frame Figma; memakai pola 05c/08c).
class MarkWashedScreen extends ConsumerWidget {
  const MarkWashedScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(closetItemsProvider);
    ClosetItem? item;
    for (final candidate in items) {
      if (candidate.id == itemId) item = candidate;
    }

    final data = item;
    if (data == null) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.itemNotFound,
                    textAlign: TextAlign.center,
                    style: AppType.title.copyWith(color: AppColors.ink2),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: l.itemBackToCloset,
                    onPressed: () => context.go('/closet'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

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
                label: l.itemBackToItem,
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/closet/item/${data.id}');
                  }
                },
              ),
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.surface3,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_laundry_service_outlined,
                    size: 30,
                    color: AppColors.accent1,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l.washTitle,
                textAlign: TextAlign.center,
                style: AppType.title.copyWith(color: AppColors.ink2),
              ),
              const SizedBox(height: 6),
              Text(
                l.washSupport(data.name),
                textAlign: TextAlign.center,
                style: AppType.support.copyWith(color: AppColors.support1),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppColors.border1),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 64,
                        height: 64,
                        child: ItemPhoto(source: data.asset, cacheWidth: 240),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.name,
                            style: AppType.cardDetail.copyWith(
                              fontSize: 12.5,
                              height: 17 / 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            closetStatusLabel(l, data.status),
                            style: AppType.cardDetail.copyWith(
                              fontSize: 10.5,
                              color: AppColors.support1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l.washInfo(data.wearsSinceWash),
                            style: AppType.cardDetail.copyWith(
                              fontSize: 10,
                              height: 14 / 10,
                              color: AppColors.label3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      key: const ValueKey('wash-cancel'),
                      label: l.commonCancel,
                      expanded: false,
                      height: 48,
                      background: AppColors.white,
                      foreground: AppColors.ink4,
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/closet/item/${data.id}');
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: PrimaryButton(
                      key: const ValueKey('wash-confirm'),
                      label: l.washConfirm,
                      expanded: false,
                      height: 48,
                      onPressed: () {
                        ref.read(closetProvider.notifier).markWashed(data.id);
                        context.go('/closet/item/${data.id}');
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(content: Text(l.washDone)));
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
