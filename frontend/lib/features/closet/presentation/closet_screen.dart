import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';
import 'package:fitin_app/features/closet/presentation/widgets/closet_category_tabs.dart';
import 'package:fitin_app/features/closet/presentation/widgets/closet_item_tile.dart';
import 'package:fitin_app/features/closet/presentation/widgets/closet_search_field.dart';
import 'package:fitin_app/features/closet/presentation/widgets/closet_sheets.dart';
import 'package:fitin_app/features/closet/presentation/widgets/closet_states.dart';
import 'package:fitin_app/features/closet/presentation/widgets/closet_status_card.dart';

/// Closet: header editorial, pencarian, filter kategori, ringkasan status,
/// dan grid 2 kolom. Semua angka dihitung dari `closetProvider`.
class ClosetScreen extends ConsumerStatefulWidget {
  const ClosetScreen({super.key});

  @override
  ConsumerState<ClosetScreen> createState() => _ClosetScreenState();
}

class _ClosetScreenState extends ConsumerState<ClosetScreen> {
  static const _debounceDelay = Duration(milliseconds: 300);
  static const _tileExtent = 168.0;

  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  ClosetCategory? _category;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, () {
      if (!mounted) return;
      setState(() => _query = value.trim());
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    setState(() => _query = '');
  }

  void _clearAll() {
    _debounce?.cancel();
    _search.clear();
    setState(() {
      _query = '';
      _category = null;
    });
  }

  List<ClosetItem> _filtered(List<ClosetItem> items) {
    final query = _query.toLowerCase();
    return [
      for (final item in items)
        if ((_category == null || item.category == _category) &&
            (query.isEmpty || _matches(item, query)))
          item,
    ];
  }

  bool _matches(ClosetItem item, String query) {
    final haystack = '${item.name} ${item.colorName} ${item.category.name}'
        .toLowerCase();
    return haystack.contains(query);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loading = ref.watch(closetLoadingProvider);
    final items = ref.watch(closetItemsProvider);
    final stats = ref.watch(closetStatsProvider);
    final counts = ref.watch(closetByCategoryProvider);

    if (loading) {
      return SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.screenMargin,
          ),
          child: const ClosetLoadingState(),
        ),
      );
    }

    final filtered = _filtered(items);
    final isFiltering = _query.isNotEmpty || _category != null;
    final isEmpty = items.isEmpty;
    final hasGrid = !isEmpty && filtered.isNotEmpty;
    final hasNoMatch = !isEmpty && filtered.isEmpty;

    final countLabel = isFiltering
        ? l.closetResultsCount(filtered.length)
        : l.closetItemsCount(items.length);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                    l.closetHeading,
                    style: AppType.title.copyWith(color: AppColors.ink2),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    l.closetSubtitle,
                    style: AppType.support.copyWith(color: AppColors.support1),
                  ),
                  const SizedBox(height: 13),
                  ClosetSearchField(
                    controller: _search,
                    hint: l.closetSearchHint,
                    onChanged: _onQueryChanged,
                    onClear: _clearSearch,
                  ),
                  const SizedBox(height: 15),
                  ClosetCategoryTabs(
                    selected: _category,
                    total: items.length,
                    counts: counts,
                    onSelected: (category) =>
                        setState(() => _category = category),
                  ),
                  if (isEmpty)
                    ClosetEmptyState(
                      onAdd: () => showAddItemSheet(context, ref),
                      onSave: () => context.go('/wishlist'),
                      onTakePhoto: () => showAddItemSheet(context, ref),
                      onSaveLink: () => context.go('/wishlist'),
                    )
                  else ...[
                    const SizedBox(height: 16),
                    ClosetStatusCard(stats: stats),
                    const SizedBox(height: 18),
                    _CountRow(
                      label: countLabel.toUpperCase(),
                      showClear: hasNoMatch,
                      clearLabel: l.closetClear,
                      addLabel: l.closetAddItem,
                      onClear: _clearAll,
                      onAdd: () => showAddItemSheet(context, ref),
                    ),
                    if (hasNoMatch)
                      ClosetNoMatchState(
                        query: _query.isNotEmpty
                            ? _search.text.trim()
                            : closetCategoryLabel(l, _category!),
                        pieceCount: items.length,
                        onClearSearch: _clearAll,
                        onAdd: () => showAddItemSheet(context, ref),
                        onTakePhoto: () => showAddItemSheet(context, ref),
                        onSaveLink: () => context.go('/wishlist'),
                      ),
                  ],
                ],
              ),
            ),
          ),
          if (hasGrid)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.screenMargin,
                18,
                AppSpace.screenMargin,
                AppSpace.contentBottomInset,
              ),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpace.gutter,
                  mainAxisSpacing: 22,
                  mainAxisExtent: _tileExtent,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = filtered[index];
                  return ClosetItemTile(
                    key: ValueKey('closet-item-${item.id}'),
                    item: item,
                    onTap: () => showClosetItemActions(context, ref, item),
                  );
                }, childCount: filtered.length),
              ),
            )
          else if (isEmpty || hasNoMatch)
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpace.contentBottomInset),
            ),
        ],
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.label,
    required this.showClear,
    required this.clearLabel,
    required this.addLabel,
    required this.onClear,
    required this.onAdd,
  });

  final String label;
  final bool showClear;
  final String clearLabel;
  final String addLabel;
  final VoidCallback onClear;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppType.sectionLabel.copyWith(
                fontSize: 10,
                letterSpacing: 0.7,
                color: AppColors.support1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (showClear)
            TextButton(
              onPressed: onClear,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                clearLabel.toUpperCase(),
                style: AppType.badge.copyWith(
                  fontSize: 10,
                  letterSpacing: 0.7,
                  color: AppColors.accent1,
                ),
              ),
            )
          else
            _AddItemButton(label: addLabel, onTap: onAdd),
        ],
      ),
    );
  }
}

class _AddItemButton extends StatelessWidget {
  const _AddItemButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.ink4,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: 32,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, size: 14, color: AppColors.white),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: AppType.chip.copyWith(
                      fontSize: 11,
                      height: 16 / 11,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
