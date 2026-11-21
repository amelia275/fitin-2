import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/utils/money.dart';
import 'package:fitin_app/core/widgets/app_chip.dart';
import 'package:fitin_app/core/widgets/section_label.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/wishlist/application/wishlist_providers.dart';
import 'package:fitin_app/features/wishlist/domain/wishlist_save.dart';
import 'package:fitin_app/features/wishlist/presentation/wishlist_labels.dart';
import 'package:fitin_app/features/wishlist/presentation/widgets/wishlist_empty_state.dart';
import 'package:fitin_app/features/wishlist/presentation/widgets/wishlist_reason_cards.dart';
import 'package:fitin_app/features/wishlist/presentation/widgets/wishlist_save_tile.dart';

/// 08 / 08e — daftar save dengan filter verdict dan alasan skip.
class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key, this.initialFilter = WishlistFilter.all});

  /// Dipakai route `/wishlist?filter=skip` (PRD §7).
  final WishlistFilter initialFilter;

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  static const _tileExtent = 228.0;

  late WishlistFilter _filter = widget.initialFilter;

  void _openNew() => context.push('/wishlist/new');

  void _open(WishlistSave save) => context.push('/wishlist/${save.id}');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loading = ref.watch(wishlistLoadingProvider);
    final saves = ref.watch(wishlistSavesProvider);
    final stats = ref.watch(wishlistStatsProvider);
    final pieceCount = ref.watch(closetItemsProvider).length;

    if (loading) {
      return SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.screenMargin,
          ),
          child: const WishlistLoadingState(),
        ),
      );
    }

    if (saves.isEmpty) {
      return SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpace.screenMargin,
            8,
            AppSpace.screenMargin,
            AppSpace.contentBottomInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.wishlistTitle,
                style: AppType.title.copyWith(color: AppColors.ink2),
              ),
              const SizedBox(height: 5),
              Text(
                l.wishlistEmptySupport,
                style: AppType.support.copyWith(color: AppColors.support1),
              ),
              WishlistEmptyState(pieceCount: pieceCount, onSave: _openNew),
            ],
          ),
        ),
      );
    }

    final filtered = [
      for (final save in saves)
        if (_filter.matches(save)) save,
    ];
    final skipSaves = [
      for (final save in filtered)
        if (save.verdict == WishlistVerdict.skip) save,
    ];

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.screenMargin,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    l.wishlistTitle,
                    style: AppType.title.copyWith(color: AppColors.ink2),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    l.wishlistSupport(
                      stats.count,
                      formatRupiah(stats.totalValue),
                    ),
                    style: AppType.support.copyWith(color: AppColors.support1),
                  ),
                  const SizedBox(height: 13),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      AppChip(
                        key: const ValueKey('wishlist-filter-all'),
                        label: l.wishlistFilterAll,
                        count: stats.count,
                        selected: _filter == WishlistFilter.all,
                        onTap: () =>
                            setState(() => _filter = WishlistFilter.all),
                      ),
                      AppChip(
                        key: const ValueKey('wishlist-filter-worth-it'),
                        label: l.wishlistFilterWorthIt,
                        selected: _filter == WishlistFilter.worthIt,
                        onTap: () =>
                            setState(() => _filter = WishlistFilter.worthIt),
                      ),
                      AppChip(
                        key: const ValueKey('wishlist-filter-unchecked'),
                        label: l.wishlistFilterUnchecked,
                        selected: _filter == WishlistFilter.unchecked,
                        onTap: () =>
                            setState(() => _filter = WishlistFilter.unchecked),
                      ),
                      AppChip(
                        key: const ValueKey('wishlist-filter-skip'),
                        label: l.wishlistFilterSkip,
                        selected: _filter == WishlistFilter.skip,
                        onTap: () =>
                            setState(() => _filter = WishlistFilter.skip),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: SectionLabel(
                          wishlistSectionLabel(l, _filter),
                          color: AppColors.support1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        (_filter == WishlistFilter.all
                                ? l.wishlistSectionNewest
                                : l.wishlistSectionCount(filtered.length))
                            .toUpperCase(),
                        style: AppType.badge.copyWith(
                          fontSize: 9,
                          height: 12 / 9,
                          letterSpacing: 0.4,
                          fontWeight: FontWeight.w500,
                          color: AppColors.label4,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.screenMargin,
              18,
              AppSpace.screenMargin,
              0,
            ),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpace.gutter,
                mainAxisSpacing: 22,
                mainAxisExtent: _tileExtent,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                if (index == filtered.length) {
                  return WishlistAddTile(
                    key: const ValueKey('wishlist-add-save'),
                    onTap: _openNew,
                  );
                }

                final save = filtered[index];
                return WishlistSaveTile(
                  key: ValueKey('wishlist-save-${save.id}'),
                  save: save,
                  onTap: () => _open(save),
                );
              }, childCount: filtered.length + 1),
            ),
          ),
          if (_filter == WishlistFilter.skip && skipSaves.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.screenMargin,
                18,
                AppSpace.screenMargin,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final save in skipSaves) ...[
                      SectionLabel(
                        save.showsKept
                            ? l.wishlistWhyFlagged
                            : l.wishlistWhySkip,
                        color: AppColors.support1,
                      ),
                      const SizedBox(height: 8),
                      WishlistWhySkipCard(save: save),
                      const SizedBox(height: 18),
                    ],
                  ],
                ),
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.screenMargin,
              18,
              AppSpace.screenMargin,
              AppSpace.contentBottomInset,
            ),
            sliver: SliverToBoxAdapter(
              child: Text(
                l.wishlistNote(pieceCount),
                style: AppType.cardDetail.copyWith(
                  fontSize: 10,
                  height: 14 / 10,
                  color: AppColors.label3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
