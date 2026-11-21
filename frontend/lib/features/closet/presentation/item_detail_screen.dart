import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/dates.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/core/widgets/secondary_button.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/application/wear_log_providers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/widgets/delete_item_sheet.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_detail_parts.dart';

/// 05 — detail item. Semua angka dihitung dari item di `closetProvider`,
/// jadi setelah log wear / edit, layar ini langsung ikut berubah.
class ItemDetailScreen extends ConsumerStatefulWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends ConsumerState<ItemDetailScreen> {
  Timer? _toastTimer;
  int? _toastCount;

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  ClosetItem? _find(List<ClosetItem> items) {
    for (final item in items) {
      if (item.id == widget.itemId) return item;
    }
    return null;
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/closet');
    }
  }

  Future<void> _openWear(ClosetItem item) async {
    final logged = await context.push<bool>('/closet/item/${item.id}/wear');
    if (logged != true || !mounted) return;

    final updated = _find(ref.read(closetItemsProvider));
    setState(() => _toastCount = updated?.wearsCount ?? item.wearsCount + 1);
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _toastCount = null);
    });
  }

  Future<void> _delete(ClosetItem item) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final remove = await showDeleteItemSheet(context, item);
    if (remove != true || !mounted) return;

    ref.read(closetProvider.notifier).remove(item.id);
    ref.read(wearLogProvider.notifier).removeForItem(item.id);
    context.go('/closet');
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.itemDeleted)));
  }

  String _support(AppLocalizations l, ClosetItem item) {
    final locale = Localizations.localeOf(context).languageCode;
    final lastWorn = item.lastWorn;
    if (lastWorn != null && isSameDay(lastWorn, DateTime.now())) {
      return l.itemSupportWornToday(ordinal(item.wearsCount));
    }
    return l.itemSupportAdded(formatDayMonthYear(item.addedAt, locale: locale));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loading = ref.watch(closetLoadingProvider);
    final item = _find(ref.watch(closetItemsProvider));

    if (loading) {
      return const Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Center(
            child: CircularProgressIndicator(color: AppColors.accent1),
          ),
        ),
      );
    }

    if (item == null) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                ItemBackBar(label: l.itemBackToCloset, onBack: _back),
                const Spacer(),
                Text(
                  l.itemNotFoundTitle,
                  textAlign: TextAlign.center,
                  style: AppType.title.copyWith(color: AppColors.ink2),
                ),
                const SizedBox(height: 8),
                Text(
                  l.itemNotFoundBody,
                  textAlign: TextAlign.center,
                  style: AppType.support.copyWith(color: AppColors.support1),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: l.itemBackToClosetCta,
                  onPressed: () => context.go('/closet'),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      );
    }

    final loggedToday =
        item.lastWorn != null && isSameDay(item.lastWorn!, DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            22,
            8,
            22,
            32 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ItemBackBar(
                label: l.itemBackToCloset,
                onBack: _back,
                trailing: ItemDeleteChip(
                  label: l.itemDelete,
                  onTap: () => _delete(item),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                item.name,
                style: AppType.title.copyWith(color: AppColors.ink2),
              ),
              const SizedBox(height: 6),
              Text(
                _support(l, item),
                style: AppType.support.copyWith(color: AppColors.support1),
              ),
              const SizedBox(height: 18),
              ItemPhotoHero(item: item, toastCount: _toastCount),
              const SizedBox(height: 16),
              ItemSummaryCard(item: item),
              const SizedBox(height: 24),
              Text(
                l.itemDetails.toUpperCase(),
                style: AppType.sectionLabel.copyWith(color: AppColors.label1),
              ),
              const SizedBox(height: 8),
              ItemSpecList(item: item),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      key: const ValueKey('item-edit'),
                      label: l.itemEdit,
                      expanded: false,
                      height: 44,
                      background: AppColors.white,
                      foreground: AppColors.ink4,
                      onPressed: () =>
                          context.push('/closet/item/${item.id}/edit'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: PrimaryButton(
                      key: const ValueKey('item-log-wear'),
                      label: loggedToday ? l.itemLoggedToday : l.itemLogWear,
                      expanded: false,
                      height: 44,
                      onPressed: loggedToday ? null : () => _openWear(item),
                    ),
                  ),
                ],
              ),
              if (item.status != ItemStatus.ready) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SecondaryButton(
                    key: const ValueKey('item-mark-washed'),
                    label: l.itemMarkWashed,
                    expanded: false,
                    height: 44,
                    background: AppColors.white,
                    foreground: AppColors.ink4,
                    onPressed: () =>
                        context.push('/closet/item/${item.id}/wash'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
