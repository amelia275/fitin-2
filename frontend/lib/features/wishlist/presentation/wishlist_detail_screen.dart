import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/network/api_config.dart';
import 'package:fitin_app/core/network/api_providers.dart';
import 'package:fitin_app/core/widgets/item_photo.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/core/widgets/secondary_button.dart';
import 'package:fitin_app/core/widgets/section_label.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';
import 'package:fitin_app/features/closet/presentation/widgets/item_detail_parts.dart';
import 'package:fitin_app/features/wishlist/application/purchase_receipt.dart';
import 'package:fitin_app/features/wishlist/application/wishlist_providers.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';
import 'package:fitin_app/features/wishlist/presentation/wishlist_labels.dart';
import 'package:fitin_app/features/wishlist/presentation/widgets/remove_save_sheet.dart';
import 'package:fitin_app/features/wishlist/presentation/widgets/wishlist_reason_cards.dart';
import 'package:fitin_app/features/wishlist/presentation/widgets/wishlist_verdict_pill.dart';

/// 08a / 08f / 08j — detail save dengan alasan, proyeksi CPW, dan aksi.
class WishlistDetailScreen extends ConsumerWidget {
  const WishlistDetailScreen({super.key, required this.saveId});

  final String saveId;

  WishlistSave? _find(List<WishlistSave> saves) {
    for (final save in saves) {
      if (save.id == saveId) return save;
    }
    return null;
  }

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/wishlist');
    }
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    WishlistSave save,
  ) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final remove = await showRemoveSaveSheet(context, save);
    if (remove != true || !context.mounted) return;

    ref.read(wishlistProvider.notifier).remove(save.id);
    context.go('/wishlist');
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.wishlistRemoved)));
  }

  void _keep(WidgetRef ref, WishlistSave save) {
    ref.read(wishlistProvider.notifier).keepAnyway(save.id);
  }

  /// `I bought it`: item masuk closet Ready, save dihapus, lalu 08d merangkum
  /// perubahan (`42 → 43`, `3 → 2`) sebelum user melengkapi detail di 08i.
  Future<void> _buy(
    BuildContext context,
    WidgetRef ref,
    WishlistSave save,
  ) async {
    final now = DateTime.now();
    final closetBefore = ref.read(closetItemsProvider).length;
    final savesBefore = ref.read(wishlistStatsProvider).count;
    final id = 'itm-${now.microsecondsSinceEpoch}';

    if (ApiConfig.isRemote) {
      final result = await ref.read(apiActionsProvider).buyWishlist(save.id);
      final item = result['item'] as Map<String, Object?>? ?? const {};
      final summary = result['summary'] as Map<String, Object?>? ?? const {};
      ref.invalidate(closetProvider);
      ref.invalidate(wishlistProvider);

      final receipt = PurchaseReceipt(
        itemId: item['id']?.toString() ?? id,
        saveId: save.id,
        name: save.name,
        category: save.category,
        colorName: save.colorName,
        colorHex: save.colorHex,
        asset: save.asset,
        price: save.price,
        closetBefore: closetBefore,
        closetAfter: (summary['items'] as num?)?.toInt() ?? closetBefore + 1,
        savesBefore: savesBefore,
        savesAfter: (summary['saves'] as num?)?.toInt() ?? savesBefore - 1,
        costPerWear: save.price,
      );
      if (context.mounted) context.go('/wishlist/bought', extra: receipt);
      return;
    }

    ref
        .read(closetProvider.notifier)
        .add(
          ClosetItem(
            id: id,
            name: save.name,
            category: save.category,
            colorName: save.colorName,
            colorHex: save.colorHex,
            asset: save.asset,
            status: ItemStatus.ready,
            price: save.price,
            addedAt: now,
          ),
        );
    ref.read(wishlistProvider.notifier).remove(save.id);

    final receipt = PurchaseReceipt(
      itemId: id,
      saveId: save.id,
      name: save.name,
      category: save.category,
      colorName: save.colorName,
      colorHex: save.colorHex,
      asset: save.asset,
      price: save.price,
      closetBefore: closetBefore,
      closetAfter: closetBefore + 1,
      savesBefore: savesBefore,
      savesAfter: savesBefore - 1,
      costPerWear: save.price,
    );

    context.go('/wishlist/bought', extra: receipt);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final loading = ref.watch(wishlistLoadingProvider);
    final save = _find(ref.watch(wishlistSavesProvider));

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

    if (save == null) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                ItemBackBar(
                  label: l.wishlistTitle,
                  onBack: () => _back(context),
                ),
                const Spacer(),
                Text(
                  l.wishlistNotFoundTitle,
                  textAlign: TextAlign.center,
                  style: AppType.title.copyWith(color: AppColors.ink2),
                ),
                const SizedBox(height: 8),
                Text(
                  l.wishlistNotFoundBody,
                  textAlign: TextAlign.center,
                  style: AppType.support.copyWith(color: AppColors.support1),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: l.wishlistBackToWishlist,
                  onPressed: () => context.go('/wishlist'),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      );
    }

    final category = closetCategoryLabel(l, save.category);
    final saved = wishlistSavedLabel(l, save.savedAt);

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
              ItemBackBar(label: l.wishlistTitle, onBack: () => _back(context)),
              const SizedBox(height: 20),
              Text(
                save.name,
                style: AppType.title.copyWith(color: AppColors.ink2),
              ),
              const SizedBox(height: 6),
              Text(
                l.wishlistDetailSupport(category, saved),
                style: AppType.support.copyWith(color: AppColors.support1),
              ),
              const SizedBox(height: 18),
              _SavePhoto(save: save),
              const SizedBox(height: 16),
              ..._reasonSection(l, save),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      key: const ValueKey('wishlist-remove-save'),
                      label: l.wishlistRemoveSave,
                      expanded: false,
                      height: 44,
                      background: AppColors.white,
                      foreground: AppColors.destructive,
                      onPressed: () => _remove(context, ref, save),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: save.isSkip && !save.showsKept
                        ? PrimaryButton(
                            key: const ValueKey('wishlist-keep-anyway'),
                            label: l.wishlistKeepAnyway,
                            expanded: false,
                            height: 44,
                            onPressed: () => _keep(ref, save),
                          )
                        : PrimaryButton(
                            key: const ValueKey('wishlist-bought'),
                            label: l.wishlistIBoughtIt,
                            expanded: false,
                            height: 44,
                            onPressed: () => _buy(context, ref, save),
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

  List<Widget> _reasonSection(AppLocalizations l, WishlistSave save) {
    if (save.isWorthIt) {
      return [
        SectionLabel(l.wishlistWhyWorks, color: AppColors.support1),
        const SizedBox(height: 8),
        WishlistWhyWorksCard(save: save),
        const SizedBox(height: 18),
        SectionLabel(l.wishlistCostPerWear, color: AppColors.support1),
        const SizedBox(height: 8),
        WishlistCostCard(save: save),
        const SizedBox(height: 18),
      ];
    }

    if (save.isSkip) {
      return [
        SectionLabel(
          save.showsKept ? l.wishlistWhyFlagged : l.wishlistWhySkip,
          color: AppColors.support1,
        ),
        const SizedBox(height: 8),
        WishlistWhySkipCard(save: save),
        const SizedBox(height: 18),
        if (save.showsKept) ...[
          SectionLabel(l.wishlistWhatHappensNow, color: AppColors.support1),
          const SizedBox(height: 8),
          const WishlistKeptNoteCard(),
          const SizedBox(height: 18),
        ] else ...[
          SectionLabel(l.wishlistInstead, color: AppColors.support1),
          const SizedBox(height: 8),
          WishlistInsteadCard(save: save),
          const SizedBox(height: 18),
        ],
      ];
    }

    return [
      SectionLabel(l.wishlistWhyUnchecked, color: AppColors.support1),
      const SizedBox(height: 8),
      const WishlistUncheckedCard(),
      const SizedBox(height: 18),
    ];
  }
}

class _SavePhoto extends StatelessWidget {
  const _SavePhoto({required this.save});

  final WishlistSave save;

  @override
  Widget build(BuildContext context) {
    final price = save.price;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 210,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ItemPhoto(source: save.asset, cacheWidth: 900),
            Positioned(
              left: 12,
              top: 12,
              child: WishlistVerdictPill(save: save, large: true),
            ),
            if (price != null)
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.onAccent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    formatRupiah(price),
                    style: AppType.badge.copyWith(
                      fontSize: 9.5,
                      height: 12 / 9.5,
                      letterSpacing: 0,
                      color: AppColors.ink4,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
