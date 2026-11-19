import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitin_app/app/l10n/generated/app_localizations.dart';
import 'package:fitin_app/app/theme/app_colors.dart';
import 'package:fitin_app/app/theme/app_spacing.dart';
import 'package:fitin_app/app/theme/app_typography.dart';
import 'package:fitin_app/core/widgets/app_chip.dart';
import 'package:fitin_app/core/widgets/primary_button.dart';
import 'package:fitin_app/features/closet/application/closet_providers.dart';
import 'package:fitin_app/features/closet/domain/closet_item.dart';
import 'package:fitin_app/features/closet/presentation/closet_labels.dart';

/// Sheet aksi per item (desain 05a–05d belum ada; ini versi sementara yang
/// memakai token & pola sheet Figma). Semua aksi langsung mengubah store,
/// jadi angka di Closet & Home ikut bergerak.
Future<void> showClosetItemActions(
  BuildContext context,
  WidgetRef ref,
  ClosetItem item,
) {
  final l = AppLocalizations.of(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;

      void run(VoidCallback action) {
        Navigator.of(sheetContext).pop();
        action();
      }

      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85,
        ),
        padding: EdgeInsets.fromLTRB(22, 10, 22, 22 + bottomInset),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpace.radiusSheet),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: _Grabber()),
              const SizedBox(height: 16),
              Text(
                l.itemActionsTitle.toUpperCase(),
                style: AppType.sectionLabel.copyWith(color: AppColors.label3),
              ),
              const SizedBox(height: 6),
              Text(
                item.name,
                style: AppType.sectionTitle.copyWith(color: AppColors.ink2),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${closetCategoryLabel(l, item.category)} · ${item.colorName} · '
                '${closetStatusLabel(l, item.status)}',
                style: AppType.cardDetail.copyWith(color: AppColors.support1),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.border5),
              if (item.isReady)
                _SheetAction(
                  icon: Icons.check_circle_outline,
                  label: l.itemActionWear,
                  onTap: () => run(
                    () => ref.read(closetProvider.notifier).markWorn(item.id),
                  ),
                ),
              if (item.needsWash)
                _SheetAction(
                  icon: Icons.local_laundry_service_outlined,
                  label: l.itemActionWash,
                  onTap: () => run(
                    () => ref.read(closetProvider.notifier).markWashed(item.id),
                  ),
                ),
              if (item.isInLaundry) ...[
                _SheetAction(
                  icon: Icons.check_circle_outline,
                  label: l.itemActionReady,
                  onTap: () => run(
                    () => ref.read(closetProvider.notifier).markReady(item.id),
                  ),
                ),
                _SheetAction(
                  icon: Icons.local_laundry_service_outlined,
                  label: l.itemActionWash,
                  onTap: () => run(
                    () => ref.read(closetProvider.notifier).markWashed(item.id),
                  ),
                ),
              ],
              if (!item.isInLaundry)
                _SheetAction(
                  icon: Icons.local_laundry_service_outlined,
                  label: l.itemActionLaundry,
                  onTap: () => run(
                    () => ref
                        .read(closetProvider.notifier)
                        .moveToLaundry(item.id),
                  ),
                ),
              _SheetAction(
                icon: Icons.delete_outline,
                label: l.itemActionDelete,
                destructive: true,
                onTap: () {
                  final messenger = ScaffoldMessenger.of(sheetContext);
                  run(() {
                    final notifier = ref.read(closetProvider.notifier);
                    notifier.remove(item.id);
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(l.itemDeleted),
                          action: SnackBarAction(
                            label: l.commonUndo,
                            onPressed: () => notifier.add(item),
                          ),
                        ),
                      );
                  });
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Form tambah cepat. Alur kamera + deteksi warna penuh menyusul di Part 4;
/// di sini item baru memakai foto & warna default kategorinya.
Future<void> showAddItemSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AddItemSheet(),
  );
}

class _AddItemSheet extends ConsumerStatefulWidget {
  const _AddItemSheet();

  @override
  ConsumerState<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends ConsumerState<_AddItemSheet> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  ClosetCategory _category = ClosetCategory.tops;
  bool _valid = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    final valid = _name.text.trim().isNotEmpty;
    if (valid != _valid) setState(() => _valid = valid);
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(22, 10, 22, 22 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpace.radiusSheet),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: _Grabber()),
            const SizedBox(height: 16),
            Text(
              l.addItemTitle,
              style: AppType.sectionTitle.copyWith(color: AppColors.ink2),
            ),
            const SizedBox(height: 14),
            _FieldLabel(l.addItemName),
            const SizedBox(height: 6),
            _SheetField(
              fieldKey: const ValueKey('add-item-name'),
              controller: _name,
              hint: l.addItemNameHint,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 14),
            _FieldLabel(l.addItemCategory),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in ClosetCategory.values)
                  AppChip(
                    key: ValueKey('add-category-${category.name}'),
                    label: closetCategoryLabel(l, category),
                    selected: _category == category,
                    onTap: () => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _FieldLabel(l.addItemPrice),
            const SizedBox(height: 6),
            _SheetField(
              fieldKey: const ValueKey('add-item-price'),
              controller: _price,
              hint: l.addItemPriceHint,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              prefix: 'Rp ',
            ),
            const SizedBox(height: 10),
            Text(
              l.addItemPhotoNote,
              style: AppType.cardDetail.copyWith(
                fontSize: 11,
                color: AppColors.label3,
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: l.addItemSave,
              onPressed: _valid ? _save : null,
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;

    final price = int.tryParse(_price.text);
    final defaults = _defaultsFor(_category);
    final now = DateTime.now();

    final item = ClosetItem(
      id: 'itm-${now.microsecondsSinceEpoch}',
      name: name,
      category: _category,
      colorName: defaults.colorName,
      colorHex: defaults.colorHex,
      asset: defaults.asset,
      tint: defaults.tint,
      status: ItemStatus.ready,
      price: price,
      addedAt: now,
    );

    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    ref.read(closetProvider.notifier).add(item);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.itemAdded)));
  }
}

({String asset, String colorName, int colorHex, int? tint}) _defaultsFor(
  ClosetCategory category,
) {
  return switch (category) {
    ClosetCategory.tops => (
      asset: 'assets/images/item_ivory_blouse.png',
      colorName: 'Ivory',
      colorHex: 0xFFEFE6DA,
      tint: null,
    ),
    ClosetCategory.bottoms => (
      asset: 'assets/images/item_trousers.png',
      colorName: 'Beige',
      colorHex: 0xFFD6C3A8,
      tint: 0xFFD6C3A8,
    ),
    ClosetCategory.shoes => (
      asset: 'assets/images/item_court_sneakers.png',
      colorName: 'White',
      colorHex: 0xFFF4F1EC,
      tint: null,
    ),
    ClosetCategory.bags => (
      asset: 'assets/images/item_everyday_tote.png',
      colorName: 'Tan',
      colorHex: 0xFFB98C63,
      tint: null,
    ),
    ClosetCategory.outerwear => (
      asset: 'assets/images/save_slip_dress.png',
      colorName: 'Camel',
      colorHex: 0xFFB98C63,
      tint: 0xFFB98C63,
    ),
  };
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.border3,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.destructive : AppColors.ink2;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: destructive ? AppColors.destructive : AppColors.accent1,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppType.body.copyWith(
                  fontSize: 14,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppType.sectionLabel.copyWith(color: AppColors.label3),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({
    required this.controller,
    required this.hint,
    this.fieldKey,
    this.autofocus = false,
    this.keyboardType,
    this.inputFormatters,
    this.prefix,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final Key? fieldKey;
  final bool autofocus;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? prefix;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border4),
      ),
      child: Row(
        children: [
          if (prefix != null) ...[
            Text(
              prefix!,
              style: AppType.body.copyWith(color: AppColors.support1),
            ),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: TextField(
              key: fieldKey,
              controller: controller,
              autofocus: autofocus,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              textCapitalization: textCapitalization,
              style: AppType.body.copyWith(color: AppColors.ink4),
              cursorColor: AppColors.accent1,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: AppType.body.copyWith(color: AppColors.support1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
